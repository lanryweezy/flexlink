import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import 'voice_input_button.dart';

class ChatInputField extends StatefulWidget {
  final TextEditingController controller;
  final Function(String) onSendMessage;
  final Function(String) onVoiceResult;
  final bool isLoading;
  final bool isComposing;

  const ChatInputField({
    super.key,
    required this.controller,
    required this.onSendMessage,
    required this.onVoiceResult,
    required this.isLoading,
    required this.isComposing,
  });

  @override
  State<ChatInputField> createState() => _ChatInputFieldState();
}

class _ChatInputFieldState extends State<ChatInputField> {
  bool _showEmojiPicker = false;

  void _handleSubmit() {
    if (widget.controller.text.trim().isNotEmpty) {
      widget.onSendMessage(widget.controller.text.trim());
      widget.controller.clear();
    }
  }

  void _toggleEmojiPicker() {
    setState(() {
      _showEmojiPicker = !_showEmojiPicker;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primaryWhite,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Emoji Picker (if enabled)
            if (_showEmojiPicker) ...[
              Container(
                height: 200,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.lightGrey,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 8,
                    childAspectRatio: 1,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: _getEmojis().length,
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () {
                        final emoji = _getEmojis()[index];
                        widget.controller.text += emoji;
                        setState(() {});
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppTheme.primaryWhite,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            _getEmojis()[index],
                            style: const TextStyle(fontSize: 20),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
            ],
            
            // Input Row
            Row(
              children: [
                // Emoji Button
                IconButton(
                  onPressed: _toggleEmojiPicker,
                  icon: Icon(
                    _showEmojiPicker ? Icons.keyboard : Icons.emoji_emotions_outlined,
                    color: AppTheme.mediumGrey,
                    size: 24,
                  ),
                ),
                
                // Text Input
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.lightGrey,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: TextField(
                      controller: widget.controller,
                      onChanged: (text) {
                        // Notify parent about composition state
                      },
                      onSubmitted: (_) => _handleSubmit(),
                      decoration: InputDecoration(
                        hintText: 'Ask me anything...',
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        hintStyle: TextStyle(
                          color: AppTheme.mediumGrey,
                          fontSize: 16,
                        ),
                      ),
                      maxLines: null,
                      textCapitalization: TextCapitalization.sentences,
                      enabled: !widget.isLoading,
                    ),
                  ),
                ),
                
                const SizedBox(width: 8),
                
                // Voice Input Button
                VoiceInputButton(
                  onVoiceResult: widget.onVoiceResult,
                  isListening: widget.isLoading,
                ),
                
                const SizedBox(width: 8),
                
                // Send Button
                Container(
                  decoration: BoxDecoration(
                    gradient: widget.isComposing && !widget.isLoading
                        ? AppTheme.primaryGradient
                        : null,
                    color: !widget.isComposing || widget.isLoading
                        ? AppTheme.lightGrey
                        : null,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: IconButton(
                    onPressed: (widget.isComposing && !widget.isLoading)
                        ? _handleSubmit
                        : null,
                    icon: widget.isLoading
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppTheme.mediumGrey,
                              ),
                            ),
                          )
                        : Icon(
                            Icons.send,
                            color: widget.isComposing
                                ? AppTheme.primaryWhite
                                : AppTheme.mediumGrey,
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<String> _getEmojis() {
    return [
      '😊', '👍', '❤️', '🎉', '💰', '📱', '⚡', '🏦',
      '📊', '💳', '🔒', '📈', '🎯', '🚀', '✨', '💎',
      '🔥', '💪', '🌟', '💯', '🎊', '🏆', '💖', '🙏',
      '👏', '🎯', '💡', '🔑', '🎁', '🏅', '💎', '⭐',
    ];
  }
} 