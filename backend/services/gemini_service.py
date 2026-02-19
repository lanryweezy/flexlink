import os
import requests
import json
from typing import Dict, List, Optional

GEMINI_API_KEY = os.getenv("GEMINI_API_KEY")
GEMINI_API_URL = "https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent"

class GeminiServiceError(Exception):
    pass

def call_gemini_api(prompt: str, context: Dict = None) -> Dict:
    """Call Gemini API with financial context and user message"""
    if not GEMINI_API_KEY:
        raise GeminiServiceError("GEMINI_API_KEY not configured")
    
    try:
        # Prepare the full prompt with context
        full_prompt = build_financial_prompt(prompt, context)
        
        headers = {
            "Content-Type": "application/json",
        }
        
        payload = {
            "contents": [{
                "parts": [{
                    "text": full_prompt
                }]
            }],
            "generationConfig": {
                "temperature": 0.7,
                "topK": 40,
                "topP": 0.95,
                "maxOutputTokens": 1024,
            },
            "safetySettings": [
                {
                    "category": "HARM_CATEGORY_HARASSMENT",
                    "threshold": "BLOCK_MEDIUM_AND_ABOVE"
                },
                {
                    "category": "HARM_CATEGORY_HATE_SPEECH",
                    "threshold": "BLOCK_MEDIUM_AND_ABOVE"
                },
                {
                    "category": "HARM_CATEGORY_SEXUALLY_EXPLICIT",
                    "threshold": "BLOCK_MEDIUM_AND_ABOVE"
                },
                {
                    "category": "HARM_CATEGORY_DANGEROUS_CONTENT",
                    "threshold": "BLOCK_MEDIUM_AND_ABOVE"
                }
            ]
        }
        
        url = f"{GEMINI_API_URL}?key={GEMINI_API_KEY}"
        response = requests.post(url, json=payload, headers=headers, timeout=30)
        
        if response.status_code != 200:
            raise GeminiServiceError(f"Gemini API error: {response.status_code} - {response.text}")
        
        data = response.json()
        
        # Extract the generated text
        if "candidates" in data and len(data["candidates"]) > 0:
            candidate = data["candidates"][0]
            if "content" in candidate and "parts" in candidate["content"]:
                generated_text = candidate["content"]["parts"][0].get("text", "")
                
                # Parse the response for structured output
                return parse_gemini_response(generated_text, context)
        
        raise GeminiServiceError("Invalid response format from Gemini API")
        
    except requests.exceptions.Timeout:
        raise GeminiServiceError("Gemini API request timed out")
    except requests.exceptions.RequestException as e:
        raise GeminiServiceError(f"Network error calling Gemini API: {str(e)}")
    except Exception as e:
        raise GeminiServiceError(f"Unexpected error calling Gemini API: {str(e)}")

def build_financial_prompt(user_message: str, context: Dict = None) -> str:
    """Build a comprehensive prompt with financial context"""
    
    base_prompt = f"""
You are Flexlink, a Nigerian fintech AI assistant. You help users with financial advice, bill payments, and banking questions.

User Message: {user_message}

"""
    
    if context:
        accounts = context.get("accounts", [])
        recent_transactions = context.get("recent_transactions", [])
        biller_transactions = context.get("biller_transactions", [])
        
        context_prompt = f"""
Financial Context:
- User has {len(accounts)} linked bank accounts
- {len(recent_transactions)} recent bank transactions
- {len(biller_transactions)} recent biller transactions (airtime, data, electricity)

Recent Biller Activity:
{json.dumps(biller_transactions, indent=2) if biller_transactions else "No recent biller activity"}

"""
        base_prompt += context_prompt
    
    base_prompt += """
Instructions:
1. Provide helpful, accurate financial advice
2. Focus on Nigerian context (NGN currency, local banks, billers)
3. Be conversational and friendly
4. If asked about specific transactions, use the context provided
5. Suggest relevant financial products or services when appropriate
6. Always prioritize user security and privacy

Response Format:
Provide a clear, helpful response in natural language. If the user asks about their financial data, use the context provided above.
"""
    
    return base_prompt

def parse_gemini_response(response_text: str, context: Dict = None) -> Dict:
    """Parse Gemini response into structured format"""
    
    # For now, return a simple structured response
    # In production, you might want to parse for specific actions or intents
    
    return {
        "action": "financial_advice",
        "parameters": {
            "context_used": context is not None,
            "response_length": len(response_text),
            "accounts_count": len(context.get("accounts", [])) if context else 0,
            "transactions_count": len(context.get("recent_transactions", [])) if context else 0
        },
        "summary": response_text[:200] + "..." if len(response_text) > 200 else response_text,
        "full_response": response_text
    } 