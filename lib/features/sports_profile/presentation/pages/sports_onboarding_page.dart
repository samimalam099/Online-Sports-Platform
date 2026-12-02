import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/location_preference.dart';
import '../../domain/entities/preferred_days.dart';
import '../../domain/entities/preferred_playing_time.dart';
import '../../domain/entities/price_preference.dart';
import '../../domain/entities/skill_level.dart';
import '../../domain/entities/sport_interest.dart';
import '../../domain/entities/sports_goal.dart';
import '../../domain/entities/sports_interest_profile.dart';
import '../providers/sports_profile_providers.dart';

import '../../../../core/localization/app_localizations.dart';
class SportsOnboardingPage extends ConsumerStatefulWidget {
  const SportsOnboardingPage({super.key});

  @override
  ConsumerState<SportsOnboardingPage> createState() =>
      _SportsOnboardingPageState();
}

class _SportsOnboardingPageState extends ConsumerState<SportsOnboardingPage> {
  int _currentStep = 0;

  final Set<String> _selectedSports = {'Cricket', 'Football'};
  final Map<String, SkillLevel> _skillMap = {
    'Cricket': SkillLevel.intermediate,
    'Football': SkillLevel.beginner,
  };
  final Set<SportsGoal> _selectedGoals = {
    SportsGoal.compete,
    SportsGoal.findAcademy
  };
  final Set<PreferredPlayingTime> _selectedTimes = {
    PreferredPlayingTime.evening
  };
  final Set<PreferredDay> _selectedDays = {
    PreferredDay.saturday,
    PreferredDay.sunday
  };
  double _radiusKm = 10.0;
  PricePreference _pricePref = PricePreference.moderate;

  void _finishOnboarding() async {
    final now = DateTime.now();
    final profile = SportsInterestProfile(
      id: 'profile_onboarded',
      userId: 'user_a',
      primarySports: _selectedSports.toList(),
      secondarySports: [],
      skillLevels: _skillMap,
      sportInterests: _selectedSports.map((s) {
        return SportInterest(
          sportId: s.toLowerCase(),
          sportName: s,
          interestScore: 90.0,
          skillLevel: _skillMap[s] ?? SkillLevel.beginner,
          priority: 1,
          lastActiveAt: now,
        );
      }).toList(),
      preferredActivities: ['Academies', 'Grounds', 'Tournaments'],
      preferredGameTypes: [],
      preferredPlayingTimes: _selectedTimes.toList(),
      preferredDays: _selectedDays.toList(),
      locationPreference: LocationPreference(
        mode: LocationPreferenceMode.customRadius,
        radiusKm: _radiusKm,
        cityName: 'Bengaluru',
      ),
      pricePreference: _pricePref,
      goals: _selectedGoals.toList(),
      lastUpdatedAt: now,
    );

    await ref.read(sportsProfileRepositoryProvider).updateProfile(profile);
    ref.invalidate(currentSportsProfileProvider);

    if (mounted) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Sports Onboarding')),
      ),
      body: SafeArea(
        child: Column(
          children: [
            LinearProgressIndicator(
              value: (_currentStep + 1) / 4,
              backgroundColor: AppColors.primary.withAlpha(30),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: AppSpacing.insetAllMd,
                child: _buildStepContent(theme),
              ),
            ),
            Padding(
              padding: AppSpacing.insetAllMd,
              child: Row(
                children: [
                  if (_currentStep > 0)
                    Expanded(
                      child: AppButton(
                        text: context.tr('Back'),
                        variant: AppButtonVariant.outlined,
                        onPressed: () => setState(() => _currentStep--),
                      ),
                    ),
                  if (_currentStep > 0) AppSpacing.gapMd,
                  Expanded(
                    child: AppButton(
                      text: _currentStep == 3
                          ? context.tr('Finish & Personalize')
                          : context.tr('Continue'),
                      onPressed: () {
                        if (_currentStep < 3) {
                          setState(() => _currentStep++);
                        } else {
                          _finishOnboarding();
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepContent(ThemeData theme) {
    switch (_currentStep) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('Which sports do you play or want to learn?'),
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            AppSpacing.gapSm,
            Text(context.tr('Select your main sports to customize your home feed.'),
                style: theme.textTheme.bodyMedium),
            AppSpacing.gapLg,
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                'Cricket',
                'Football',
                'Tennis',
                'Badminton',
                'Basketball',
                'Squash',
                'Swimming'
              ].map((s) {
                final isSel = _selectedSports.contains(s);
                return FilterChip(
                  label: Text(context.tr(s)),
                  selected: isSel,
                  onSelected: (val) {
                    setState(() {
                      if (val) {
                        _selectedSports.add(s);
                      } else {
                        _selectedSports.remove(s);
                      }
                    });
                  },
                );
              }).toList(),
            ),
          ],
        );

      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('Set your Skill Level'),
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            AppSpacing.gapSm,
            Text(
                context.tr('We match coaches, academies & tournaments based on your skill.'),
                style: theme.textTheme.bodyMedium),
            AppSpacing.gapLg,
            ..._selectedSports.map((s) {
              return AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.tr(s),
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    AppSpacing.gapSm,
                    DropdownButton<SkillLevel>(
                      value: _skillMap[s] ?? SkillLevel.beginner,
                      isExpanded: true,
                      items: SkillLevel.values.map((lvl) {
                        return DropdownMenuItem(
                          value: lvl,
                          child:
                              Text('${context.tr(lvl.displayName)} - ${context.tr(lvl.description)}'),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _skillMap[s] = val);
                        }
                      },
                    ),
                  ],
                ),
              );
            }),
          ],
        );

      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('What are your main goals?'),
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            AppSpacing.gapSm,
            Text(context.tr('Choose all that apply.'), style: theme.textTheme.bodyMedium),
            AppSpacing.gapLg,
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: SportsGoal.values.map((g) {
                final isSel = _selectedGoals.contains(g);
                return FilterChip(
                  label: Text(context.tr(g.displayName)),
                  selected: isSel,
                  onSelected: (val) {
                    setState(() {
                      if (val) {
                        _selectedGoals.add(g);
                      } else {
                        _selectedGoals.remove(g);
                      }
                    });
                  },
                );
              }).toList(),
            ),
          ],
        );

      case 3:
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.tr('Preferences & Location'),
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            AppSpacing.gapSm,
            Text(context.tr('Fine-tune your schedule and distance limits.'),
                style: theme.textTheme.bodyMedium),
            AppSpacing.gapLg,
            Text(context.tr('Preferred Travel Radius ({toInt} km):', {'toInt': '${_radiusKm.toInt()}'}),
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            Slider(
              value: _radiusKm,
              min: 2,
              max: 50,
              divisions: 48,
              label: context.tr('{toInt} km', {'toInt': '${_radiusKm.toInt()}'}),
              onChanged: (val) => setState(() => _radiusKm = val),
            ),
            AppSpacing.gapMd,
            Text(context.tr('Preferred Playing Time:'),
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            Wrap(
              spacing: 8,
              children: PreferredPlayingTime.values.map((t) {
                final isSel = _selectedTimes.contains(t);
                return FilterChip(
                  label: Text(context.tr(t.displayName)),
                  selected: isSel,
                  onSelected: (val) {
                    setState(() {
                      if (val) {
                        _selectedTimes.add(t);
                      } else {
                        _selectedTimes.remove(t);
                      }
                    });
                  },
                );
              }).toList(),
            ),
          ],
        );
    }
  }
}
