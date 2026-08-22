import 'package:flutter/material.dart';
import 'package:learnova/screens/Auth/log_in_screen.dart';
import 'package:learnova/screens/chat/support_chat_screen.dart';
import 'package:learnova/state_mangment/Auth/auth_provider.dart';
import 'package:learnova/state_mangment/Auth/login_provider.dart';
import 'package:learnova/state_mangment/course_chat_state.dart';
import 'package:learnova/state_mangment/home_page/profile_provider.dart';
import 'package:learnova/state_mangment/theme_provider.dart';
import 'package:learnova/widgets/loading_widget.dart'; // ✅ استيراد LoadingWidget
import 'package:provider/provider.dart';
import 'package:crop_your_image/crop_your_image.dart';
import 'package:easy_localization/easy_localization.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;
    final backgroundColor = theme.scaffoldBackgroundColor;
    final cardColor = theme.cardColor;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black87;
    final secondaryTextColor = theme.textTheme.bodySmall?.color ?? Colors.grey;
    final dividerColor = theme.dividerColor;
    final appBarIconColor = theme.appBarTheme.iconTheme?.color ?? textColor;

    final userId = context.read<AuthProvider>().userModel!.id;
    final themeProvider = context.watch<ThemeProvider>();

    return ChangeNotifierProvider(
      create: (_) => ProfileProvider(userId: userId),
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          title: Text(
            'Learnova',
            style: TextStyle(
              color: primaryColor,
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
        ),
        body: Consumer<ProfileProvider>(
          builder: (context, provider, child) {
            if (provider.pickedImageBytes != null &&
                provider.croppedImageBytes == null) {
              return _buildCropUI(
                context,
                provider,
                backgroundColor,
                cardColor,
              );
            }

            // ✅ استبدال CircularProgressIndicator بـ LoadingWidget
            if (provider.isLoading) {
              return const LoadingWidget();
            }
            if (provider.errorMessage != null && provider.avatarUrl.isEmpty) {
              return Center(
                child: Text(
                  'Error: ${provider.errorMessage}',
                  style: TextStyle(color: textColor),
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  _buildHeaderSection(provider, primaryColor, textColor),
                  const SizedBox(height: 20),
                  _buildBalanceCard(
                    provider,
                    primaryColor,
                    cardColor,
                    textColor,
                    secondaryTextColor,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'personal_info'.tr(),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildPersonalInfoCard(
                    provider,
                    primaryColor,
                    context,
                    cardColor,
                    textColor,
                    secondaryTextColor,
                    dividerColor,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'account'.tr(),

                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildAccountCard(
                    provider,
                    primaryColor,
                    cardColor,
                    textColor,
                    secondaryTextColor,
                    dividerColor,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'settings'.tr(),

                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildSettingsCard(
                    context,
                    themeProvider,
                    primaryColor,
                    cardColor,
                    textColor,
                    secondaryTextColor,
                    dividerColor,
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ---------- واجهة القص ----------
  Widget _buildCropUI(
    BuildContext context,
    ProfileProvider state,
    Color backgroundColor,
    Color cardColor,
  ) {
    return Column(
      children: [
        Expanded(
          child: Crop(
            image: state.pickedImageBytes!,
            controller: state.cropController,
            onCropped: (result) {
              if (result is CropSuccess) {
                state.setCroppedImage(result.croppedImage);
              } else if (result is CropFailure) {
                debugPrint("Cropping failed: ${result.cause}");
              }
            },
            aspectRatio: 1 / 1,
            withCircleUi: true,
            baseColor: backgroundColor,
            maskColor: Colors.black.withOpacity(0.6),
          ),
        ),
        Container(
          color: cardColor,
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: () => state.cancelCropping(),
                child: Text(
                  'Cancel',
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
              ),
              ElevatedButton(
                onPressed: () => state.startCropping(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Crop & Save',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------- Header ----------
  Widget _buildHeaderSection(
    ProfileProvider provider,
    Color primaryColor,
    Color textColor,
  ) {
    return Center(
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: CircleAvatar(
                  radius: 46,
                  child: ClipOval(
                    child: provider.isUploadingImage
                        ? Center(
                            child: SizedBox(
                              width: 30,
                              height: 30,
                              child: CircularProgressIndicator(
                                color: primaryColor,
                              ),
                            ),
                          )
                        : provider.avatarUrl.isNotEmpty
                        ? Image.network(
                            provider.avatarUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Icon(
                              Icons.person,
                              size: 46,
                              color: primaryColor,
                            ),
                          )
                        : Icon(Icons.person, size: 46, color: primaryColor),
                  ),
                ),
              ),
              Positioned(
                bottom: 2,
                right: 2,
                child: GestureDetector(
                  onTap: provider.isUploadingImage ? null : provider.pickImage,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: primaryColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(
                      Icons.camera_alt_rounded,
                      color: Colors.white,
                      size: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            provider.userName.isNotEmpty
                ? provider.userName
                : provider.fullName,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.emoji_events_outlined,
                  size: 14,
                  color: primaryColor,
                ),
                const SizedBox(width: 6),
                Text(
                  provider.userLevel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------- بطاقة الرصيد ----------
  Widget _buildBalanceCard(
    ProfileProvider provider,
    Color primaryColor,
    Color cardColor,
    Color textColor,
    Color secondaryTextColor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primaryColor.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'current_balance'.tr(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: secondaryTextColor,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '\$${provider.balance.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.account_balance_wallet_outlined,
              color: primaryColor,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  // ---------- المعلومات الشخصية ----------
  Widget _buildPersonalInfoCard(
    ProfileProvider provider,
    Color primaryColor,
    BuildContext context,
    Color cardColor,
    Color textColor,
    Color secondaryTextColor,
    Color dividerColor,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primaryColor.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          _buildInfoRow(
            Icons.phone_outlined,
            'phone_number'.tr(),
            provider.phoneNumber,
            () => _showEditDialog(
              context,
              'phone_number'.tr(),
              provider.phoneNumber,
              (val) => provider.updatePhone(val),
            ),
            primaryColor,
            textColor,
            secondaryTextColor,
          ),
          Divider(height: 1, color: dividerColor, indent: 16, endIndent: 16),
          _buildInfoRow(
            Icons.school_outlined,
            'education_level'.tr(),
            provider.educationLevel,
            () => _showEditDialog(
              context,
              'education_level'.tr(),
              provider.educationLevel,
              (val) => provider.updateEducation(val),
            ),
            primaryColor,
            textColor,
            secondaryTextColor,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String title,
    String value,
    VoidCallback onEdit,
    Color primaryColor,
    Color textColor,
    Color secondaryTextColor,
  ) {
    return Padding(
      padding: const EdgeInsets.all(14.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: primaryColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 11, color: secondaryTextColor),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.edit_outlined,
              size: 18,
              color: secondaryTextColor,
            ),
            onPressed: onEdit,
          ),
        ],
      ),
    );
  }

  // ---------- بطاقة الحساب ----------
  Widget _buildAccountCard(
    ProfileProvider provider,
    Color primaryColor,
    Color cardColor,
    Color textColor,
    Color secondaryTextColor,
    Color dividerColor,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primaryColor.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          _buildInfoRowReadOnly(
            Icons.email_outlined,
            'email'.tr(),
            provider.email,
            primaryColor,
            textColor,
            secondaryTextColor,
          ),
          Divider(height: 1, color: dividerColor, indent: 16, endIndent: 16),
          _buildInfoRowReadOnly(
            Icons.person_outline,
            'full_name'.tr(),
            provider.fullName,
            primaryColor,
            textColor,
            secondaryTextColor,
          ),
          Divider(height: 1, color: dividerColor, indent: 16, endIndent: 16),
          _buildInfoRowReadOnly(
            Icons.cake_outlined,
            'date_of_birth'.tr(),
            provider.dateOfBirth,
            primaryColor,
            textColor,
            secondaryTextColor,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRowReadOnly(
    IconData icon,
    String title,
    String value,
    Color primaryColor,
    Color textColor,
    Color secondaryTextColor,
  ) {
    return Padding(
      padding: const EdgeInsets.all(14.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: primaryColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 11, color: secondaryTextColor),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------- بطاقة الإعدادات ----------
  Widget _buildSettingsCard(
    BuildContext context,
    ThemeProvider themeProvider,
    Color primaryColor,
    Color cardColor,
    Color textColor,
    Color secondaryTextColor,
    Color dividerColor,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primaryColor.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.nightlight_round_outlined,
                    color: primaryColor,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'dark_mode'.tr(),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                ),
                Switch(
                  value: themeProvider.isDarkMode,
                  activeThumbColor: primaryColor,
                  onChanged: (val) {
                    themeProvider.toggleDarkMode(val);
                  },
                ),
              ],
            ),
          ),

          Divider(height: 1, color: dividerColor, indent: 16, endIndent: 16),

          // Language
          _buildSettingsRow(
            Icons.language_outlined,
            'language'.tr(),
            () => _showLanguageDialog(context),
            primaryColor,
            textColor,
            secondaryTextColor,
          ),

          Divider(height: 1, color: dividerColor, indent: 16, endIndent: 16),

          _buildSettingsRow(
            Icons.support_agent_outlined,
            'contact_support'.tr(),
            () => _openSupportChat(context),
            primaryColor,
            textColor,
            secondaryTextColor,
          ),

          Divider(height: 1, color: dividerColor, indent: 16, endIndent: 16),

          _buildSignOutRow(context, context.read<AuthProvider>()),
        ],
      ),
    );
  }

  Widget _buildSettingsRow(
    IconData icon,
    String title,
    VoidCallback onTap,
    Color primaryColor,
    Color textColor,
    Color secondaryTextColor,
  ) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: primaryColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: secondaryTextColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSignOutRow(BuildContext context, AuthProvider authProvider) {
    return InkWell(
      onTap: () => _handleLogout(context, authProvider),
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFEE2E2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.logout_rounded,
                color: Color(0xFFDC2626),
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            Text(
              'sign_out'.tr(),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFFDC2626),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openSupportChat(BuildContext context) async {
    final chatState = CourseChatState();

    try {
      final conversation = await chatState.createSupportConversation();

      if (!context.mounted) {
        return;
      }

      if (conversation == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to connect with support')),
        );

        return;
      }

      final authProvider = context.read<AuthProvider>();
      final user = authProvider.userModel;

      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User information is unavailable')),
        );

        return;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider(
            create: (_) => CourseChatState(),
            child: SupportChatScreen(
              conversationId: conversation.id,
              currentUserId: user.id,
            ),
          ),
        ),
      );
    } finally {
      chatState.dispose();
    }
  }

  void _showEditDialog(
    BuildContext context,
    String title,
    String initialValue,
    Function(String) onSave,
  ) {
    final controller = TextEditingController(text: initialValue);
    showDialog(
      context: context,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        final primaryColor = theme.primaryColor;
        final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black87;
        final secondaryTextColor =
            theme.textTheme.bodySmall?.color ?? Colors.grey;
        final cardColor = theme.cardColor;

        return AlertDialog(
          backgroundColor: cardColor,
          title: Text('Edit $title', style: TextStyle(color: textColor)),
          content: TextField(
            controller: controller,
            style: TextStyle(color: textColor),
            decoration: InputDecoration(
              hintText: 'Enter new $title',
              hintStyle: TextStyle(color: secondaryTextColor),
              border: const OutlineInputBorder(),
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                'Cancel',
                style: TextStyle(color: secondaryTextColor),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                final newValue = controller.text.trim();
                if (newValue.isNotEmpty) {
                  onSave(newValue);
                }
                Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
              child: const Text('Save', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  // ✅ دالة معالجة تسجيل الخروج مع استخدام LoadingWidget
  // ✅ دالة معالجة تسجيل الخروج مع التوجيه إلى LogInScreen
  Future<void> _handleLogout(
    BuildContext context,
    AuthProvider authProvider,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black87;
        final cardColor = theme.cardColor;

        return AlertDialog(
          backgroundColor: cardColor,
          title: Text('Confirm Logout', style: TextStyle(color: textColor)),
          content: Text(
            'Are you sure you want to logout?',
            style: TextStyle(color: textColor),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text(
                'Logout',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      // ✅ عرض شاشة تحميل
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const Scaffold(
            backgroundColor: Colors.white,
            body: LoadingWidget(),
          ),
        ),
      );

      final success = await authProvider.logout();

      // ✅ إغلاق شاشة التحميل
      if (context.mounted) {
        Navigator.pop(context);
      }

      // ✅ التوجيه إلى LogInScreen مع توفير LoginProvider
      if (context.mounted) {
        if (success) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (_) => ChangeNotifierProvider(
                create: (_) => LoginProvider(),
                child: const LogInScreen(),
              ),
            ),
            (route) => false, // يزيل جميع الشاشات السابقة
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Logout failed. Please try again.')),
          );
        }
      }
    }
  }
}

void _showLanguageDialog(BuildContext context) {
  final currentLocale = context.locale;

  showDialog(
    context: context,
    builder: (dialogContext) {
      final theme = Theme.of(dialogContext);

      return AlertDialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'language'.tr(),
          style: TextStyle(
            color: theme.textTheme.bodyLarge?.color,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<Locale>(
              value: const Locale('en'),
              groupValue: currentLocale,
              title: Text('english'.tr()),
              secondary: const Text('🇬🇧', style: TextStyle(fontSize: 22)),
              onChanged: (locale) async {
                if (locale == null) return;

                await context.setLocale(locale);

                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
              },
            ),

            RadioListTile<Locale>(
              value: const Locale('ar'),
              groupValue: currentLocale,
              title: Text('arabic'.tr()),
              secondary: const Text('🇸🇦', style: TextStyle(fontSize: 22)),
              onChanged: (locale) async {
                if (locale == null) return;

                await context.setLocale(locale);

                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
              },
            ),
          ],
        ),
      );
    },
  );
}
