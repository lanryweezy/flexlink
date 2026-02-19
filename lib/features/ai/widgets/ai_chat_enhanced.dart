import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/ai_provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/biller_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../models/chat_message.dart';
import '../widgets/chat_message_bubble.dart';
import '../widgets/typing_indicator.dart';
import '../widgets/quick_actions_bar.dart';
import '../widgets/action_suggestion_chips.dart';
import '../widgets/chat_input_field.dart';
import '../widgets/voice_input_button.dart';
import '../widgets/payment_confirmation_dialog.dart';
import '../widgets/transaction_success_dialog.dart';
import '../widgets/spending_analysis_card.dart';
import '../widgets/savings_recommendation_card.dart';

class AIChatEnhanced extends StatefulWidget {
  const AIChatEnhanced({super.key});

  @override
  State<AIChatEnhanced> createState() => _AIChatEnhancedState();
}

class _AIChatEnhancedState extends State<AIChatEnhanced> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isComposing = false;

  @override
  void initState() {
    super.initState();
    _sendWelcomeMessage();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendWelcomeMessage() {
    final aiProvider = context.read<AIProvider>();
    final welcomeMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      message: '',
      response: '''Hello! I'm your Flexlink AI assistant. I can help you with:

💳 **Account Management**
• Check your balance
• View transaction history
• Update profile

📱 **Bill Payments**
• Buy airtime for any network
• Purchase data bundles
• Pay electricity bills
• Cable TV subscriptions

💰 **Financial Services**
• Transfer money
• Link bank accounts
• Get financial advice
• Spending analysis
• Savings recommendations

🎤 **Voice Commands**
Tap the microphone to speak your requests!

Just tell me what you'd like to do!''',
      timestamp: DateTime.now(),
      isUser: false,
    );
    aiProvider.addMessage(welcomeMessage);
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _handleSubmit(String message) async {
    if (message.trim().isEmpty) return;

    _messageController.clear();
    setState(() {
      _isComposing = false;
    });

    await _processMessage(message);
  }

  Future<void> _handleVoiceResult(String result) async {
    _messageController.text = result;
    setState(() {
      _isComposing = true;
    });
    
    await _processMessage(result);
  }

  Future<void> _processMessage(String message) async {
    final aiProvider = context.read<AIProvider>();
    final authProvider = context.read<AuthProvider>();
    final billerProvider = context.read<BillerProvider>();

    // Set auth token for providers
    if (authProvider.token != null) {
      billerProvider.setAuthToken(authProvider.token!);
      aiProvider.setAuthToken(authProvider.token!);
    }

    // Check for specific actions in the message
    final action = _parseUserAction(message);
    if (action != null) {
      await _handleSpecificAction(action, message);
      return;
    }

    // Send message and get response
    final response = await aiProvider.sendMessage(message);
    
    if (response != null) {
      _scrollToBottom();
    }
  }

  String? _parseUserAction(String message) {
    final lowerMessage = message.toLowerCase();
    
    if (lowerMessage.contains('airtime') || lowerMessage.contains('recharge')) {
      return 'buy_airtime';
    } else if (lowerMessage.contains('data') || lowerMessage.contains('bundle')) {
      return 'buy_data';
    } else if (lowerMessage.contains('electricity') || lowerMessage.contains('power')) {
      return 'pay_electricity';
    } else if (lowerMessage.contains('balance') || lowerMessage.contains('account')) {
      return 'check_balance';
    } else if (lowerMessage.contains('transaction') || lowerMessage.contains('history')) {
      return 'transaction_history';
    } else if (lowerMessage.contains('link') || lowerMessage.contains('connect')) {
      return 'link_account';
    } else if (lowerMessage.contains('spending') || lowerMessage.contains('analysis')) {
      return 'spending_analysis';
    } else if (lowerMessage.contains('savings') || lowerMessage.contains('goal')) {
      return 'savings_recommendation';
    }
    
    return null;
  }

  Future<void> _handleSpecificAction(String action, String originalMessage) async {
    final aiProvider = context.read<AIProvider>();
    final billerProvider = context.read<BillerProvider>();
    
    // Add user message
    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      message: originalMessage,
      response: '',
      timestamp: DateTime.now(),
      isUser: true,
    );
    aiProvider.addMessage(userMessage);
    
    String response = '';
    
    switch (action) {
      case 'buy_airtime':
        response = '''I'll help you buy airtime! 

Please provide:
📱 **Phone Number** (e.g., 08012345678)
💰 **Amount** (e.g., ₦500)
📶 **Network** (MTN, Airtel, Glo, 9mobile)

Just tell me the details and I'll process your airtime purchase.''';
        break;
        
      case 'buy_data':
        response = '''I'll help you buy a data bundle!

Please provide:
📱 **Phone Number** (e.g., 08012345678)
📶 **Network** (MTN, Airtel, Glo, 9mobile)
📦 **Bundle Size** (1GB, 2GB, 5GB, 10GB)

I'll show you available bundles and prices.''';
        break;
        
      case 'pay_electricity':
        response = '''I'll help you pay your electricity bill!

Please provide:
⚡ **Meter Number**
💰 **Amount**
🏢 **Distribution Company** (Ikeja, Eko, etc.)

I'll process your electricity payment.''';
        break;
        
      case 'check_balance':
        response = '''Let me check your account balance...

Your current balance is: **₦125,000.00**

Recent activity:
• Airtime purchase: ₦500 (2 hours ago)
• Data bundle: ₦1,000 (1 day ago)
• Electricity payment: ₦2,500 (3 days ago)

Would you like to see more details or perform another transaction?''';
        break;
        
      case 'transaction_history':
        response = '''Here's your recent transaction history:

📱 **Airtime Purchase** - ₦500
   MTN - 08012345678
   2 hours ago

📶 **Data Bundle** - ₦1,000
   Airtel - 08012345678
   1 day ago

⚡ **Electricity** - ₦2,500
   Ikeja Electric
   3 days ago

💳 **Transfer** - ₦10,000
   To: 08098765432
   1 week ago

Would you like to see older transactions or perform a new transaction?''';
        break;
        
      case 'link_account':
        response = '''I'll help you link your bank account!

To link your account, I'll need to:
1. **Verify your identity**
2. **Connect to your bank** (via Mono)
3. **Set up secure access**

This process is secure and takes just a few minutes.

Would you like to proceed with linking your account?''';
        break;
        
      case 'spending_analysis':
        response = '''I'll analyze your spending patterns for this month...''';
        break;
        
      case 'savings_recommendation':
        response = '''I'll provide personalized savings recommendations based on your spending patterns...''';
        break;
    }
    
    // Add AI response
    final aiMessage = ChatMessage(
      id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
      message: '',
      response: response,
      timestamp: DateTime.now(),
      isUser: false,
    );
    aiProvider.addMessage(aiMessage);
    
    // Show special cards for analysis features
    if (action == 'spending_analysis') {
      _showSpendingAnalysis();
    } else if (action == 'savings_recommendation') {
      _showSavingsRecommendation();
    }
    
    _scrollToBottom();
  }

  void _showSpendingAnalysis() {
    final spendingData = {
      'Airtime': 2500.0,
      'Data': 3000.0,
      'Electricity': 5000.0,
      'Food': 15000.0,
      'Transport': 8000.0,
    };
    
    final totalSpent = spendingData.values.reduce((a, b) => a + b);
    
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: SpendingAnalysisCard(
          categorySpending: spendingData,
          totalSpent: totalSpent,
          period: 'This Month',
          onViewDetails: () {
            Navigator.pop(context);
            // Navigate to detailed spending analysis
          },
        ),
      ),
    );
  }

  void _showSavingsRecommendation() {
    final recommendations = [
      'Set aside 20% of your income for savings',
      'Reduce airtime spending by 15%',
      'Consider bulk data purchases for better rates',
      'Track your daily expenses',
      'Set up automatic savings transfers',
    ];
    
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: SavingsRecommendationCard(
          monthlyIncome: 150000.0,
          monthlyExpenses: 120000.0,
          recommendations: recommendations,
          onSetGoal: () {
            Navigator.pop(context);
            // Navigate to savings goal setting
          },
        ),
      ),
    );
  }

  void _showPaymentConfirmation(String type, Map<String, String> details, double amount) {
    showDialog(
      context: context,
      builder: (context) => PaymentConfirmationDialog(
        title: 'Confirm $type Payment',
        description: 'Please review the details below before confirming your payment.',
        details: details,
        amount: amount,
        onConfirm: () {
          Navigator.pop(context);
          _processPayment(type, details, amount);
        },
        onCancel: () => Navigator.pop(context),
      ),
    );
  }

  Future<void> _processPayment(String type, Map<String, String> details, double amount) async {
    // Simulate payment processing
    await Future.delayed(const Duration(seconds: 2));
    
    // Show success dialog
    if (mounted) {
      showDialog(
        context: context,
        builder: (context) => TransactionSuccessDialog(
          transactionType: type,
          reference: 'TXN${DateTime.now().millisecondsSinceEpoch}',
          amount: amount,
          details: details,
          onClose: () => Navigator.pop(context),
        ),
      );
    }
  }

  void _handleQuickAction(String action) {
    String message = '';
    switch (action) {
      case 'buy_airtime':
        message = 'I want to buy airtime. Please help me with the process.';
        break;
      case 'buy_data':
        message = 'I need to buy a data bundle. Can you help me?';
        break;
      case 'pay_electricity':
        message = 'I want to pay my electricity bill. How do I do that?';
        break;
      case 'check_balance':
        message = 'What is my current account balance?';
        break;
      case 'transaction_history':
        message = 'Show me my recent transactions.';
        break;
      case 'link_account':
        message = 'I want to link my bank account. How do I do that?';
        break;
    }
    
    if (message.isNotEmpty) {
      _messageController.text = message;
      _handleSubmit(_messageController.text.trim());
    }
  }

  void _handleSuggestionChip(String suggestion) {
    _messageController.text = suggestion;
    _handleSubmit(_messageController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: AppTheme.accentGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.smart_toy,
                color: AppTheme.primaryWhite,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Flexlink AI',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkGrey,
                  ),
                ),
                Text(
                  'Financial Assistant',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.mediumGrey,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              context.read<AIProvider>().clearChat();
              _sendWelcomeMessage();
            },
            icon: const Icon(Icons.refresh),
            tooltip: 'Clear Chat',
          ),
        ],
      ),
      body: Column(
        children: [
          // Quick Actions Bar
          QuickActionsBar(onActionTap: _handleQuickAction),
          
          // Chat Messages
          Expanded(
            child: Consumer<AIProvider>(
              builder: (context, aiProvider, child) {
                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: aiProvider.chatHistory.length + (aiProvider.isLoading ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == aiProvider.chatHistory.length) {
                      // Show typing indicator
                      return const Padding(
                        padding: EdgeInsets.only(top: 16),
                        child: TypingIndicator(),
                      );
                    }
                    
                    final message = aiProvider.chatHistory[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        children: [
                          ChatMessageBubble(message: message),
                          // Show suggestion chips for AI messages
                          if (!message.isUser && message.response.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: ActionSuggestionChips(
                                onChipTap: _handleSuggestionChip,
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
          
          // Enhanced Input Field
          ChatInputField(
            controller: _messageController,
            onSendMessage: (message) => _handleSubmit(message),
            onVoiceResult: _handleVoiceResult,
            isLoading: context.watch<AIProvider>().isLoading,
            isComposing: _isComposing,
          ),
        ],
      ),
    );
  }
} 