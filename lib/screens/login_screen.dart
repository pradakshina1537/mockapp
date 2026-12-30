import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockapp/models/learner_profile.dart';
import 'package:mockapp/state/app_state.dart';
import 'package:mockapp/theme/heritage_feedback.dart';
import 'package:mockapp/widgets/heritage_avatar_badge.dart';
import 'package:mockapp/widgets/heritage_logo.dart';

/// Authentication, registration, and guest-entry screen using [HeritageLogo]
/// with a pinned bottom action bar for convenient one-tap profile creation or
/// guest exploration.
class LoginScreen extends StatefulWidget {
  /// Creates [LoginScreen].
  const LoginScreen({required this.appState, super.key});

  /// Application state controller.
  final AppState appState;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _pinController = TextEditingController();
  HeritageAvatar _selectedAvatar = HeritageAvatar.terracottaVessel;
  bool _obscurePin = true;
  String? _errorMessage;
  bool _isBusy = false;

  @override
  void dispose() {
    _nameController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });

    final AuthActionResult result = await widget.appState.registerProfile(
      displayName: _nameController.text,
      avatar: _selectedAvatar,
      pin: _pinController.text,
    );

    if (!mounted) {
      return;
    }
    setState(() {
      _isBusy = false;
      _errorMessage = result.errorMessage;
    });
  }

  Future<void> _handleProfileTap(LearnerProfile profile) async {
    String? enteredPin;
    if (profile.hasPin) {
      enteredPin = await _promptForPin(profile);
      if (enteredPin == null || !mounted) {
        return;
      }
    }

    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });

    final AuthActionResult result = await widget.appState.loginWithProfile(
      profileId: profile.id,
      pin: enteredPin,
    );

    if (!mounted) {
      return;
    }
    setState(() {
      _isBusy = false;
      _errorMessage = result.errorMessage;
    });
  }

  Future<String?> _promptForPin(LearnerProfile profile) async {
    final TextEditingController dialogPinController = TextEditingController();
    final String? result = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text('Enter PIN for ${profile.displayName}'),
          content: TextField(
            controller: dialogPinController,
            autofocus: true,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 4,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            decoration: const InputDecoration(
              labelText: '4-digit PIN',
              hintText: '••••',
            ),
            onSubmitted: (String value) => Navigator.of(dialogContext).pop(value),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(dialogPinController.text),
              child: const Text('Unlock'),
            ),
          ],
        );
      },
    );
    dialogPinController.dispose();
    return result;
  }

  Future<void> _handleGuestLogin() async {
    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });
    await widget.appState.continueAsGuest(avatar: _selectedAvatar);
    if (!mounted) {
      return;
    }
    setState(() => _isBusy = false);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final HeritageFeedback feedback = HeritageFeedback.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final List<LearnerProfile> savedProfiles = widget.appState.profiles;

    return Scaffold(
      appBar: AppBar(
        actions: <Widget>[
          IconButton(
            tooltip: isDark ? 'Switch to Light Theme' : 'Switch to Dark Theme',
            onPressed: () => widget.appState.setThemeMode(
              isDark ? ThemeMode.light : ThemeMode.dark,
            ),
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            border: Border(top: BorderSide(color: scheme.outlineVariant)),
          ),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isBusy ? null : _handleGuestLogin,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      icon: const Icon(Icons.explore_outlined),
                      label: const Text('Continue as Guest'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _isBusy ? null : _handleRegister,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      icon: const Icon(Icons.login),
                      label: const Text('Create & Enter Archive'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: <Widget>[
              const Center(
                child: HeritageLogo.login(
                  title: 'Mindora',
                  subtitle: 'Heritage & Cultural Learning Archive',
                ),
              ),
              const SizedBox(height: 20),
              if (_errorMessage != null) ...<Widget>[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: feedback.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: feedback.error),
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(Icons.error_outline, color: feedback.error),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: feedback.onErrorContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],
              if (savedProfiles.isNotEmpty) ...<Widget>[
                Text('Quick Sign-In', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                ...savedProfiles.map(
                  (LearnerProfile profile) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ListTile(
                        leading: HeritageAvatarBadge(avatar: profile.avatar),
                        title: Text(profile.displayName),
                        subtitle: Text(
                          profile.isGuest
                              ? 'Guest session • ${profile.totalPoints} XP'
                              : '${profile.totalPoints} XP${profile.hasPin ? ' • PIN protected' : ''}',
                        ),
                        trailing: Icon(
                          profile.hasPin
                              ? Icons.lock_outline
                              : Icons.arrow_forward_ios,
                          size: 18,
                          color: scheme.onSurfaceVariant,
                        ),
                        onTap: _isBusy ? null : () => _handleProfileTap(profile),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        'Create Learner Profile',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _nameController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Display Name',
                          hintText: 'e.g. Aarav or Meera',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _pinController,
                        obscureText: _obscurePin,
                        keyboardType: TextInputType.number,
                        maxLength: 4,
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: InputDecoration(
                          labelText: 'Optional 4-Digit PIN',
                          hintText: 'Leave blank for quick sign-in',
                          prefixIcon: const Icon(Icons.pin_outlined),
                          suffixIcon: IconButton(
                            tooltip: _obscurePin ? 'Show PIN' : 'Hide PIN',
                            onPressed: () {
                              setState(() => _obscurePin = !_obscurePin);
                            },
                            icon: Icon(
                              _obscurePin
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Choose Your Heritage Avatar',
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: HeritageAvatar.values.map((HeritageAvatar av) {
                          final bool selected = av == _selectedAvatar;
                          return ChoiceChip(
                            selected: selected,
                            avatar: HeritageAvatarBadge(
                              avatar: av,
                              radius: 13,
                              selected: selected,
                            ),
                            label: Text(av.label),
                            onSelected: (_) {
                              setState(() => _selectedAvatar = av);
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
