import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../state/walkly_state.dart';
import '../theme/walkly_theme.dart';
import '../widgets/ruler_slider.dart';

class WalklyOnboardingScreen extends StatefulWidget {
  const WalklyOnboardingScreen({super.key, required this.state});

  final WalklyState state;

  @override
  State<WalklyOnboardingScreen> createState() => _WalklyOnboardingScreenState();
}

class _WalklyOnboardingScreenState extends State<WalklyOnboardingScreen>
    with WidgetsBindingObserver {
  final PageController _pageController = PageController();
  int _step = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Refresh permission badges automatically when returning from Android Battery Settings
    if (state == AppLifecycleState.resumed) {
      widget.state.refreshPermissions();
    }
  }

  void _nextStep() {
    HapticFeedback.lightImpact();
    if (_step < 2) {
      setState(() => _step++);
      _pageController.animateToPage(
        _step,
        duration: const Duration(milliseconds: 340),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.state.completeOnboarding();
    }
  }

  void _prevStep() {
    if (_step > 0) {
      setState(() => _step--);
      _pageController.animateToPage(
        _step,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WalklyColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Progress Bar (1 of 3, 2 of 3, 3 of 3)
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 8),
              child: Row(
                children: [
                  if (_step > 0)
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: GestureDetector(
                        onTap: _prevStep,
                        child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 18,
                          color: WalklyColors.ink,
                        ),
                      ),
                    ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: (_step + 1) / 3.0,
                        minHeight: 5,
                        backgroundColor: WalklyColors.surfaceSoft,
                        valueColor: const AlwaysStoppedAnimation(
                          WalklyColors.coral,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    '${_step + 1} of 3',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: WalklyColors.ink,
                    ),
                  ),
                ],
              ),
            ),

            // 3 Onboarding Pages
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _Step1BodyProfile(state: widget.state),
                  _Step2ActivityLevel(state: widget.state),
                  _Step3Permissions(state: widget.state),
                ],
              ),
            ),

            // Bottom Full-Width Coral CTA
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 20),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: WalklyColors.coral,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 17),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  onPressed: _nextStep,
                  child: Text(
                    _step < 2 ? 'Continue' : 'Start Walking',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Step1BodyProfile extends StatelessWidget {
  const _Step1BodyProfile({required this.state});

  final WalklyState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 20),
      children: [
        Text('Tell us about you', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text(
          'Used to calculate accurate calories & stride length',
          style: theme.textTheme.bodyMedium?.copyWith(fontSize: 14.5),
        ),
        const SizedBox(height: 22),

        // Age Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: walklyCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Age',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: WalklyColors.inkMuted,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _RoundStepper(
                    icon: Icons.remove_rounded,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      state.setAge(state.age - 1);
                    },
                  ),
                  Text(
                    '${state.age} yrs',
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                      color: WalklyColors.ink,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  _RoundStepper(
                    icon: Icons.add_rounded,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      state.setAge(state.age + 1);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Weight Card with Horizontal Ruler Tick Slider
        Container(
          padding: const EdgeInsets.all(20),
          decoration: walklyCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Weight',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: WalklyColors.inkMuted,
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  '${state.weightKg} kg',
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                    color: WalklyColors.ink,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              RulerTickSlider(
                value: state.weightKg,
                min: 35,
                max: 140,
                onChanged: state.setWeightKg,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Height Card with Horizontal Ruler Tick Slider
        Container(
          padding: const EdgeInsets.all(20),
          decoration: walklyCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Height',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: WalklyColors.inkMuted,
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  '${state.heightCm} cm',
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                    color: WalklyColors.ink,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              RulerTickSlider(
                value: state.heightCm,
                min: 130,
                max: 210,
                onChanged: state.setHeightCm,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Step2ActivityLevel extends StatelessWidget {
  const _Step2ActivityLevel({required this.state});

  final WalklyState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visuals = [
      (
        Icons.chair_alt_rounded,
        WalklyColors.inkMuted,
        WalklyColors.surfaceSoft,
      ),
      (
        Icons.directions_walk_rounded,
        WalklyColors.amber,
        WalklyColors.amberSoft,
      ),
      (
        Icons.directions_run_rounded,
        WalklyColors.coral,
        WalklyColors.coralSoft,
      ),
      (Icons.bolt_rounded, WalklyColors.coral, WalklyColors.coralSoft),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 20),
      children: [
        Text('Your activity level', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text(
          'We will personalize your daily step goal',
          style: theme.textTheme.bodyMedium?.copyWith(fontSize: 14.5),
        ),
        const SizedBox(height: 22),
        ...List.generate(ActivityLevel.values.length, (i) {
          final lvl = ActivityLevel.values[i];
          final selected = state.activityLevel == lvl;
          final vis = visuals[i];
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: GestureDetector(
              onTap: () => state.setActivityLevel(lvl),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.all(18),
                decoration: walklyCardDecoration(
                  radius: 22,
                  border: Border.all(
                    color: selected ? WalklyColors.coral : Colors.transparent,
                    width: 2.0,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: selected ? WalklyColors.coral : vis.$3,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        vis.$1,
                        color: selected ? Colors.white : vis.$2,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(lvl.title, style: theme.textTheme.titleMedium),
                          const SizedBox(height: 2),
                          Text(lvl.subtitle, style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                    if (selected)
                      Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(
                          color: WalklyColors.coral,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _Step3Permissions extends StatelessWidget {
  const _Step3Permissions({required this.state});

  final WalklyState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final perms = state.permissions;

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 20),
      children: [
        Text('Enable live tracking', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text(
          'Grant two quick permissions for accurate background counting',
          style: theme.textTheme.bodyMedium?.copyWith(fontSize: 14.5),
        ),
        const SizedBox(height: 24),

        // Permission 1: Physical Activity
        Container(
          padding: const EdgeInsets.all(20),
          decoration: walklyCardDecoration(),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(
                  color: WalklyColors.coralSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.directions_run_rounded,
                  color: WalklyColors.coral,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Physical Activity',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Reads your phone motion sensor to count steps accurately.',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    perms.physicalActivity
                        ? _AllowedPill()
                        : _AllowButton(onTap: state.requestPhysicalActivity),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Permission 2: Battery No Restrictions
        Container(
          padding: const EdgeInsets.all(20),
          decoration: walklyCardDecoration(),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(
                  color: WalklyColors.blueSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.battery_charging_full_rounded,
                  color: WalklyColors.blue,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Battery: No Restrictions',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Prevents Android from pausing background step tracking.',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    perms.batteryUnrestricted
                        ? _AllowedPill()
                        : _AllowButton(onTap: state.requestBatteryUnrestricted),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RoundStepper extends StatelessWidget {
  const _RoundStepper({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: const BoxDecoration(
          color: WalklyColors.surfaceSoft,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: WalklyColors.ink, size: 22),
      ),
    );
  }
}

class _AllowedPill extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: WalklyColors.mintSoft,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle_rounded, color: WalklyColors.mint, size: 16),
          SizedBox(width: 6),
          Text(
            'Allowed',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: WalklyColors.mint,
            ),
          ),
        ],
      ),
    );
  }
}

class _AllowButton extends StatelessWidget {
  const _AllowButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
        decoration: BoxDecoration(
          color: WalklyColors.coral,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Text(
          'Allow',
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
