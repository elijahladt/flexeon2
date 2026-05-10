import 'package:flexeon/providers/app_controller.dart';
import 'package:flexeon/widgets/body_selector.dart';
import 'package:flexeon/widgets/pain_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _injuryController = TextEditingController();
  final _ageController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final List<String> _durationOptions = const [
    'Under 1 week',
    '1-4 weeks',
    '1-3 months',
    '3-6 months',
    '6+ months',
  ];

  int _painBaseline = 3;
  String _duration = '1-4 weeks';
  List<String> _selectedParts = <String>[];
  bool _seededFromProfile = false;

  @override
  void dispose() {
    _injuryController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = ref.watch(appControllerProvider);
    final profile = controller.profile;

    if (!_seededFromProfile && profile != null) {
      _seedForm(profile);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Onboarding')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Let us tailor your rehab plan.',
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: 10),
                Text(
                  'Capture your injury, baseline pain, and affected regions so Flexeon can personalize progress tracking and exercise suggestions.',
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _injuryController,
                        decoration: const InputDecoration(
                          labelText: 'Injury type',
                          hintText: 'Example: Rotator cuff strain',
                          prefixIcon: Icon(Icons.healing_outlined),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Describe the main injury or concern.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _ageController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Age',
                          prefixIcon: Icon(Icons.cake_outlined),
                        ),
                        validator: (value) {
                          final age = int.tryParse(value ?? '');
                          if (age == null || age < 10 || age > 120) {
                            return 'Enter a valid age.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: _duration,
                        decoration: const InputDecoration(
                          labelText: 'How long has this been happening?',
                          prefixIcon: Icon(Icons.schedule_rounded),
                        ),
                        items: _durationOptions
                            .map(
                              (option) => DropdownMenuItem<String>(
                                value: option,
                                child: Text(option),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _duration = value);
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: BodySelector(
                    selectedParts: _selectedParts,
                    onChanged: (parts) =>
                        setState(() => _selectedParts = parts),
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: PainSlider(
                    value: _painBaseline,
                    label: 'Baseline pain today',
                    onChanged: (value) => setState(() => _painBaseline = value),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: controller.isBusy ? null : _save,
                    child: Text(
                      controller.isBusy
                          ? 'Saving profile...'
                          : 'Save profile and continue',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _seedForm(profile) {
    _seededFromProfile = true;
    _injuryController.text = profile.injury;
    _ageController.text = profile.age.toString();
    _painBaseline = profile.painBaseline;
    _duration = profile.injuryDuration.isEmpty
        ? _duration
        : profile.injuryDuration;
    _selectedParts = List<String>.from(profile.bodyParts);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedParts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Select at least one affected body region.'),
        ),
      );
      return;
    }

    await ref
        .read(appControllerProvider)
        .saveOnboarding(
          injury: _injuryController.text.trim(),
          age: int.parse(_ageController.text.trim()),
          painBaseline: _painBaseline,
          injuryDuration: _duration,
          bodyParts: _selectedParts,
        );

    if (!mounted) {
      return;
    }

    final error = ref.read(appControllerProvider).errorMessage;
    if (error == null) {
      context.go('/dashboard');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile saved. Dashboard is ready.')),
      );
    }
  }
}
