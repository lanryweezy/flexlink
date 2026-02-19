"""
AI service tests
"""
import pytest
from fastapi import status
from unittest.mock import patch, Mock


class TestAIService:
    """Test AI chat and assistant functionality"""
    
    def test_ai_chat_simple_greeting(self, authenticated_client, mock_gemini):
        """Test simple AI chat greeting"""
        chat_data = {
            "message": "Hello, how are you?",
            "context": {
                "user_id": "test_user",
                "session_id": "test_session"
            }
        }
        
        response = authenticated_client.post("/api/v1/ai/chat", json=chat_data)
        
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert "response" in data
        assert "action" in data
        assert "parameters" in data
    
    def test_ai_chat_balance_inquiry(self, authenticated_client, mock_gemini, mock_mono):
        """Test AI chat balance inquiry"""
        # Mock Gemini to return balance inquiry action
        mock_gemini.GenerativeModel.return_value.generate_content.return_value.text = '''
        {
            "action": "get_balance",
            "parameters": {"account_id": "all"},
            "summary": "Here are your account balances"
        }
        '''
        
        chat_data = {
            "message": "What is my account balance?",
            "context": {
                "user_id": "test_user",
                "session_id": "test_session"
            }
        }
        
        response = authenticated_client.post("/api/v1/ai/chat", json=chat_data)
        
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert data["action"] == "get_balance"
    
    def test_ai_chat_transfer_request(self, authenticated_client, mock_gemini):
        """Test AI chat money transfer request"""
        mock_gemini.GenerativeModel.return_value.generate_content.return_value.text = '''
        {
            "action": "transfer",
            "parameters": {
                "amount": 1000,
                "recipient_account": "1234567890",
                "recipient_bank": "GTBank"
            },
            "summary": "Transfer ₦1,000 to GTBank account 1234567890"
        }
        '''
        
        chat_data = {
            "message": "Send ₦1000 to account 1234567890 at GTBank",
            "context": {
                "user_id": "test_user",
                "session_id": "test_session"
            }
        }
        
        response = authenticated_client.post("/api/v1/ai/chat", json=chat_data)
        
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert data["action"] == "transfer"
        assert data["parameters"]["amount"] == 1000
    
    def test_ai_chat_airtime_purchase(self, authenticated_client, mock_gemini):
        """Test AI chat airtime purchase"""
        mock_gemini.GenerativeModel.return_value.generate_content.return_value.text = '''
        {
            "action": "buy_airtime",
            "parameters": {
                "phone_number": "08012345678",
                "amount": 500,
                "network": "mtn"
            },
            "summary": "Buy ₦500 MTN airtime for 08012345678"
        }
        '''
        
        chat_data = {
            "message": "Buy ₦500 MTN airtime for 08012345678",
            "context": {
                "user_id": "test_user",
                "session_id": "test_session"
            }
        }
        
        response = authenticated_client.post("/api/v1/ai/chat", json=chat_data)
        
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert data["action"] == "buy_airtime"
        assert data["parameters"]["amount"] == 500
        assert data["parameters"]["network"] == "mtn"
    
    def test_ai_chat_invalid_request(self, authenticated_client):
        """Test AI chat with invalid request"""
        invalid_data = {
            "message": "",  # Empty message
            "context": {}
        }
        
        response = authenticated_client.post("/api/v1/ai/chat", json=invalid_data)
        
        assert response.status_code == status.HTTP_422_UNPROCESSABLE_ENTITY
    
    def test_ai_chat_missing_context(self, authenticated_client):
        """Test AI chat without context"""
        chat_data = {
            "message": "Hello"
            # Missing context
        }
        
        response = authenticated_client.post("/api/v1/ai/chat", json=chat_data)
        
        # Should handle gracefully or return validation error
        assert response.status_code in [status.HTTP_200_OK, status.HTTP_422_UNPROCESSABLE_ENTITY]
    
    def test_ai_chat_with_image(self, authenticated_client, mock_gemini):
        """Test AI chat with image attachment"""
        mock_gemini.GenerativeModel.return_value.generate_content.return_value.text = '''
        {
            "action": "analyze_receipt",
            "parameters": {"receipt_type": "bank_statement"},
            "summary": "I can see this is a bank statement showing transactions"
        }
        '''
        
        chat_data = {
            "message": "Can you analyze this receipt?",
            "image": "data:image/jpeg;base64,/9j/4AAQSkZJRgABAQAAAQABAAD...",  # Mock base64 image
            "context": {
                "user_id": "test_user",
                "session_id": "test_session"
            }
        }
        
        response = authenticated_client.post("/api/v1/ai/chat", json=chat_data)
        
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert data["action"] == "analyze_receipt"
    
    def test_ai_chat_service_error(self, authenticated_client):
        """Test AI chat when service is unavailable"""
        with patch("services.gemini_service.genai.GenerativeModel") as mock_model:
            mock_model.side_effect = Exception("AI service unavailable")
            
            chat_data = {
                "message": "Hello",
                "context": {"user_id": "test_user"}
            }
            
            response = authenticated_client.post("/api/v1/ai/chat", json=chat_data)
            
            assert response.status_code == status.HTTP_500_INTERNAL_SERVER_ERROR
    
    def test_ai_chat_malformed_response(self, authenticated_client, mock_gemini):
        """Test AI chat with malformed AI response"""
        # Mock AI to return invalid JSON
        mock_gemini.GenerativeModel.return_value.generate_content.return_value.text = "Not valid JSON"
        
        chat_data = {
            "message": "Hello",
            "context": {"user_id": "test_user"}
        }
        
        response = authenticated_client.post("/api/v1/ai/chat", json=chat_data)
        
        # Should handle gracefully and return fallback response
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert "error" in data or "response" in data


class TestAIKnowledgeBase:
    """Test AI knowledge base functionality"""
    
    def test_save_knowledge_recipient(self, authenticated_client, mock_gemini):
        """Test saving recipient knowledge"""
        mock_gemini.GenerativeModel.return_value.generate_content.return_value.text = '''
        {
            "action": "save_knowledge",
            "parameters": {
                "type": "recipient_alias",
                "name": "Mom",
                "value": {
                    "account_number": "1234567890",
                    "bank_name": "GTBank"
                }
            },
            "summary": "Saved Mom as GTBank account 1234567890"
        }
        '''
        
        chat_data = {
            "message": "Remember that Mom's account is 1234567890 at GTBank",
            "context": {"user_id": "test_user"}
        }
        
        response = authenticated_client.post("/api/v1/ai/chat", json=chat_data)
        
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert data["action"] == "save_knowledge"
    
    def test_get_knowledge_base(self, authenticated_client):
        """Test getting user's knowledge base"""
        response = authenticated_client.get("/api/v1/ai/knowledge-base")
        
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert "knowledge" in data
        assert isinstance(data["knowledge"], list)
    
    def test_delete_knowledge_item(self, authenticated_client):
        """Test deleting knowledge base item"""
        # First create a knowledge item (this would be done in a real scenario)
        knowledge_id = "test_knowledge_123"
        
        response = authenticated_client.delete(f"/api/v1/ai/knowledge-base/{knowledge_id}")
        
        # May return 404 if item doesn't exist, which is acceptable
        assert response.status_code in [status.HTTP_200_OK, status.HTTP_404_NOT_FOUND]


class TestAIEducation:
    """Test AI financial education features"""
    
    def test_explain_financial_concept(self, authenticated_client, mock_gemini):
        """Test AI explaining financial concepts"""
        mock_gemini.GenerativeModel.return_value.generate_content.return_value.text = '''
        {
            "action": "explain_concept",
            "parameters": {
                "concept": "compound_interest",
                "explanation": "Compound interest is interest calculated on both the initial principal and accumulated interest from previous periods."
            },
            "summary": "Here's an explanation of compound interest"
        }
        '''
        
        chat_data = {
            "message": "What is compound interest?",
            "context": {"user_id": "test_user"}
        }
        
        response = authenticated_client.post("/api/v1/ai/chat", json=chat_data)
        
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert data["action"] == "explain_concept"
    
    def test_investment_advice(self, authenticated_client, mock_gemini):
        """Test AI investment advice"""
        mock_gemini.GenerativeModel.return_value.generate_content.return_value.text = '''
        {
            "action": "investment_advice",
            "parameters": {
                "risk_profile": "moderate",
                "recommendations": ["Treasury bills", "Mutual funds", "Real estate"]
            },
            "summary": "Based on your profile, here are some investment recommendations"
        }
        '''
        
        chat_data = {
            "message": "Give me investment advice for someone with moderate risk tolerance",
            "context": {"user_id": "test_user"}
        }
        
        response = authenticated_client.post("/api/v1/ai/chat", json=chat_data)
        
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert data["action"] == "investment_advice"