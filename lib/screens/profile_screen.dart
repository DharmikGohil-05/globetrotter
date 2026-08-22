import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../constants/colors.dart';
import '../constants/styles.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final StorageService _storageService = StorageService();
  
  // Profile settings state values
  String _selectedLanguage = 'English';
  String _travelStyle = 'Luxury & Cultural';
  String _preferredCurrency = 'USD (\$)';
  bool _sharePublicly = true;
  bool _budgetReminders = true;
  bool _flightAlerts = false;
  bool _localTelemetry = false;

  void _onLogout() {
    _storageService.logout();
    
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Logged out successfully.', style: AppStyles.bodySans(color: AppColors.softWhite)),
        backgroundColor: AppColors.deepForest,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
      ),
    );
  }

  void _onDeleteAccount() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.warmCream,
        shape: const RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
        title: Text(
          'Delete Account Permanently',
          style: AppStyles.titleSerif(fontSize: 20, color: AppColors.terracotta),
        ),
        content: Text(
          'Are you sure you want to delete your GlobeTrotter account? This will wipe all curated trips, database files, and local logs. This action is irreversible.',
          style: AppStyles.bodySans(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cancel',
              style: AppStyles.bodySans(color: AppColors.mutedGray, fontWeight: FontWeight.bold),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await _storageService.clearAllData(); // reset database
              _onLogout(); // kick out
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.terracotta,
              foregroundColor: AppColors.softWhite,
            ),
            child: Text(
              'Delete Account',
              style: AppStyles.bodySans(color: AppColors.softWhite, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _changeLanguage() {
    final List<String> languages = ['English', 'Français', 'Español', '日本語'];
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.warmCream,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SELECT LANGUAGE',
                style: AppStyles.bodySans(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.mutedGray, letterSpacing: 1.0),
              ),
              const SizedBox(height: 16),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: languages.length,
                  itemBuilder: (context, index) {
                    final lang = languages[index];
                    final isSelected = _selectedLanguage == lang;
                    return ListTile(
                      title: Text(
                        lang,
                        style: AppStyles.bodySans(
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? AppColors.sageGreen : AppColors.deepCharcoal,
                        ),
                      ),
                      trailing: isSelected ? const Icon(Icons.check, color: AppColors.sageGreen) : null,
                      onTap: () {
                        setState(() => _selectedLanguage = lang);
                        Navigator.of(context).pop();
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _changeTravelStyle() {
    final List<String> styles = ['Luxury & Cultural', 'Adventure & Exploration', 'Culinary & Tasting', 'Budget Backpacker', 'Wellness & Relaxing'];
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.warmCream,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SELECT TRAVEL STYLE',
                style: AppStyles.bodySans(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.mutedGray, letterSpacing: 1.0),
              ),
              const SizedBox(height: 16),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: styles.length,
                  itemBuilder: (context, index) {
                    final st = styles[index];
                    final isSelected = _travelStyle == st;
                    return ListTile(
                      title: Text(
                        st,
                        style: AppStyles.bodySans(
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? AppColors.sageGreen : AppColors.deepCharcoal,
                        ),
                      ),
                      trailing: isSelected ? const Icon(Icons.check, color: AppColors.sageGreen) : null,
                      onTap: () {
                        setState(() => _travelStyle = st);
                        Navigator.of(context).pop();
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _changeCurrency() {
    final List<String> currencies = ['USD (\$)', 'EUR (€)', 'JPY (¥)', 'GBP (£)'];
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.warmCream,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SELECT PREFERRED CURRENCY',
                style: AppStyles.bodySans(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.mutedGray, letterSpacing: 1.0),
              ),
              const SizedBox(height: 16),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: currencies.length,
                  itemBuilder: (context, index) {
                    final curr = currencies[index];
                    final isSelected = _preferredCurrency == curr;
                    return ListTile(
                      title: Text(
                        curr,
                        style: AppStyles.bodySans(
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? AppColors.sageGreen : AppColors.deepCharcoal,
                        ),
                      ),
                      trailing: isSelected ? const Icon(Icons.check, color: AppColors.sageGreen) : null,
                      onTap: () {
                        setState(() => _preferredCurrency = curr);
                        Navigator.of(context).pop();
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _clearCache() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('GlobeTrotter cache purged successfully (0.8 MB).', style: AppStyles.bodySans(color: AppColors.softWhite)),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final email = _storageService.currentUserEmail ?? 'explorer@globetrotter.com';
    final initial = email.isNotEmpty ? email[0].toUpperCase() : 'E';
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth > 1024;

    // ── Profile Hero Card (left on desktop, top on mobile) ────────────────────
    Widget profileCard = Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: AppStyles.radiusLg,
        border: Border.all(color: AppColors.softSage.withValues(alpha: 0.4)),
        boxShadow: AppStyles.shadowSoft,
      ),
      child: Column(
        children: [
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(color: AppColors.deepForest, shape: BoxShape.circle, boxShadow: AppStyles.shadowSoft),
            alignment: Alignment.center,
            child: Text(initial, style: AppStyles.titleSerif(fontSize: 32, color: AppColors.softWhite, fontWeight: FontWeight.normal)),
          ),
          const SizedBox(height: 14),
          Text('Travel Explorer', style: AppStyles.titleSerif(fontSize: 20)),
          const SizedBox(height: 4),
          Text(email, style: AppStyles.bodySans(fontSize: 13, color: AppColors.mutedGray), textAlign: TextAlign.center),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(color: AppColors.softSage.withValues(alpha: 0.3), borderRadius: AppStyles.radiusMd),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.verified_outlined, size: 16, color: AppColors.sageGreen),
              const SizedBox(width: 6),
              Text('Active Explorer', style: AppStyles.bodySans(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.sageGreen)),
            ]),
          ),
          if (isDesktop) ...[  
            const SizedBox(height: 32),
            _buildActionTile(icon: Icons.logout_outlined, title: 'Sign Out', color: AppColors.deepForest, onTap: _onLogout),
            const SizedBox(height: 12),
            _buildActionTile(icon: Icons.delete_forever_outlined, title: 'Delete Account', color: AppColors.terracotta, onTap: _onDeleteAccount),
          ],
        ],
      ),
    );

    // ── Settings List ─────────────────────────────────────────────────────────
    List<Widget> settingsContent = [
      _buildSectionHeader('TRAVEL PROFILE'),
      const SizedBox(height: 8),
      _buildSettingsTile(icon: Icons.flight_takeoff_outlined, title: 'Travel Signature Style', trailingText: _travelStyle, onTap: _changeTravelStyle),
      const SizedBox(height: 12),
      _buildSettingsTile(icon: Icons.payments_outlined, title: 'Preferred Currency', trailingText: _preferredCurrency, onTap: _changeCurrency),
      const SizedBox(height: 12),
      _buildSettingsTile(icon: Icons.language_outlined, title: 'Language Preference', trailingText: _selectedLanguage, onTap: _changeLanguage),
      const SizedBox(height: 12),
      _buildSettingsTile(
        icon: Icons.bookmark_border,
        title: 'Saved Destinations',
        trailingText: '4 locations',
        onTap: () {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              backgroundColor: AppColors.warmCream,
              shape: const RoundedRectangleBorder(borderRadius: AppStyles.radiusMd),
              title: Text('Saved Destinations', style: AppStyles.titleSerif(fontSize: 18)),
              content: Wrap(
                spacing: 8, runSpacing: 8,
                children: ['Kyoto, Japan', 'Amalfi Coast, Italy', 'Chamonix, France', 'Reykjavik, Iceland'].map((dest) {
                  return Chip(label: Text(dest, style: AppStyles.bodySans(fontSize: 11)), backgroundColor: AppColors.softWhite, side: const BorderSide(color: AppColors.softSage));
                }).toList(),
              ),
            ),
          );
        },
      ),
      const SizedBox(height: 24),
      _buildSectionHeader('TRAVEL ALERTS'),
      const SizedBox(height: 8),
      _buildSwitchTile(icon: Icons.notifications_active_outlined, title: 'Budget Warnings', value: _budgetReminders, onChanged: (val) => setState(() => _budgetReminders = val)),
      const SizedBox(height: 12),
      _buildSwitchTile(icon: Icons.notifications_none_outlined, title: 'Flight Status Alerts', value: _flightAlerts, onChanged: (val) => setState(() => _flightAlerts = val)),
      const SizedBox(height: 24),
      _buildSectionHeader('PRIVACY & TELEMETRY'),
      const SizedBox(height: 8),
      _buildSwitchTile(icon: Icons.public_outlined, title: 'Share Journeys Publicly', value: _sharePublicly, onChanged: (val) => setState(() => _sharePublicly = val)),
      const SizedBox(height: 12),
      _buildSwitchTile(icon: Icons.analytics_outlined, title: 'Enable Local Telemetry', value: _localTelemetry, onChanged: (val) => setState(() => _localTelemetry = val)),
      const SizedBox(height: 24),
      _buildSectionHeader('STORAGE & CACHE'),
      const SizedBox(height: 8),
      _buildSettingsTile(icon: Icons.cleaning_services_outlined, title: 'Purge Temporary Cache', trailingText: '0.8 MB', onTap: _clearCache),
      if (!isDesktop) ...[  
        const SizedBox(height: 24),
        _buildSectionHeader('ACCOUNT OPTIONS'),
        const SizedBox(height: 8),
        _buildActionTile(icon: Icons.logout_outlined, title: 'Sign Out Account', color: AppColors.deepForest, onTap: _onLogout),
        const SizedBox(height: 12),
        _buildActionTile(icon: Icons.delete_forever_outlined, title: 'Delete Account Permanently', color: AppColors.terracotta, onTap: _onDeleteAccount),
      ],
    ];

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Profile Settings', style: AppStyles.titleSerif(fontSize: 22)),
        centerTitle: !isDesktop,
      ),
      body: SafeArea(
        child: isDesktop
            // ── Desktop: 2-col layout ────────────────────────────────────────
            ? Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  padding: const EdgeInsets.all(40),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left: profile card (300px)
                      SizedBox(width: 300, child: profileCard),
                      const SizedBox(width: 40),
                      // Right: settings
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: settingsContent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            // ── Mobile: single column ────────────────────────────────────────
            : Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 800),
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 10.0, bottom: 120.0),
                    children: [
                      Center(child: profileCard),
                      const SizedBox(height: 32),
                      ...settingsContent,
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 6.0),
      child: Text(
        title,
        style: AppStyles.bodySans(
          fontSize: 9,
          fontWeight: FontWeight.bold,
          color: AppColors.mutedGray,
          letterSpacing: 1.0,
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String trailingText,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: AppStyles.radiusMd,
        border: Border.all(color: AppColors.softSage.withValues(alpha: 0.4)),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: AppColors.deepForest, size: 20),
        title: Text(
          title,
          style: AppStyles.bodySans(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              trailingText,
              style: AppStyles.bodySans(fontSize: 13, color: AppColors.mutedGray),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_ios, size: 12, color: AppColors.mutedGray),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: AppStyles.radiusMd,
        border: Border.all(color: AppColors.softSage.withValues(alpha: 0.4)),
      ),
      child: ListTile(
        leading: Icon(icon, color: AppColors.deepForest, size: 20),
        title: Text(
          title,
          style: AppStyles.bodySans(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        trailing: Switch(
          value: value,
          onChanged: onChanged,
          activeColor: AppColors.sageGreen,
          activeTrackColor: AppColors.softSage,
          inactiveThumbColor: AppColors.mutedGray,
          inactiveTrackColor: AppColors.warmCream,
        ),
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        borderRadius: AppStyles.radiusMd,
        border: Border.all(color: AppColors.softSage.withValues(alpha: 0.4)),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: color, size: 20),
        title: Text(
          title,
          style: AppStyles.bodySans(fontSize: 14, fontWeight: FontWeight.bold, color: color),
        ),
        trailing: Icon(Icons.arrow_forward_ios, size: 12, color: color.withValues(alpha: 0.5)),
      ),
    );
  }
}
