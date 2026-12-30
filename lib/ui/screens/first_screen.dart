import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/palindrome.dart';
import '../../providers/user_provider.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/primary_button.dart';
import 'second_screen.dart';

class FirstScreen extends StatefulWidget {
  const FirstScreen({super.key});

  @override
  State<FirstScreen> createState() => _FirstScreenState();
}

class _FirstScreenState extends State<FirstScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _palindromeController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _palindromeController.dispose();
    super.dispose();
  }

  void _onCheckPressed() {
    FocusScope.of(context).unfocus();
    final sentence = _palindromeController.text.trim();

    if (sentence.isEmpty) {
      showMinimalSnackBar(
        context,
        message: 'Please enter text in Palindrome to check',
      );
      return;
    }

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final resultMessage =
        isPalindrome(sentence) ? 'isPalindrome' : 'not palindrome';

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Palindrome Check',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          content: Text(
            resultMessage,
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: AppColors.textDark,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                'OK',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _onNextPressed() {
    FocusScope.of(context).unfocus();
    final name = _nameController.text.trim();

    if (name.isEmpty) {
      showMinimalSnackBar(
        context,
        message: 'Please enter your name',
      );
      return;
    }

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    context.read<UserProvider>().setUserName(name);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const SecondScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/background.png',
              fit: BoxFit.cover,
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 24,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight - 48,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            'assets/images/avatar.png',
                            width: 116,
                            height: 116,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(height: 51),
                          _StyledTextField(
                            controller: _nameController,
                            hintText: 'Name',
                            textInputAction: TextInputAction.next,
                          ),
                          const SizedBox(height: 15),
                          _StyledTextField(
                            controller: _palindromeController,
                            hintText: 'Palindrome',
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _onCheckPressed(),
                          ),
                          const SizedBox(height: 45),
                          PrimaryButton(
                            label: 'CHECK',
                            onPressed: _onCheckPressed,
                          ),
                          const SizedBox(height: 15),
                          PrimaryButton(
                            label: 'NEXT',
                            onPressed: _onNextPressed,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StyledTextField extends StatelessWidget {
  const _StyledTextField({
    required this.controller,
    required this.hintText,
    required this.textInputAction,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String hintText;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted,
      style: GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        height: 24 / 16,
        color: AppColors.textDark,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          height: 24 / 16,
          color: AppColors.placeholder,
        ),
        filled: true,
        fillColor: AppColors.white,
        isDense: true,
        contentPadding: const EdgeInsets.fromLTRB(20, 10, 16, 10),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.border,
            width: 0.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.primary,
            width: 1.2,
          ),
        ),
      ),
    );
  }
}
