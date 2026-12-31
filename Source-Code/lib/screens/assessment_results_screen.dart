import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../data/assessment_questions_data.dart';
import '../providers/supply_share_provider.dart';
import '../widgets/responsive_container.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';
import '../widgets/supply_card.dart';

/// Displays calculated preparedness readiness, missing actions, priority improvements,
/// and a functional action to generate a follow-up checklist.
class AssessmentResultsScreen extends StatelessWidget {
  const AssessmentResultsScreen({
    super.key,
    required this.answers,
    required this.onRetake,
    this.onChecklistGenerated,
  });

  final Map<String, AssessmentOption> answers;
  final VoidCallback onRetake;
  final VoidCallback? onChecklistGenerated;

  @override
  Widget build(BuildContext context) {
    final questions = AssessmentQuestionsData.questions;
    final maxPoints = questions.length * 2;
    final earnedPoints =
        answers.values.fold<int>(0, (sum, opt) => sum + opt.points);
    final ratio = maxPoints == 0 ? 0.0 : earnedPoints / maxPoints;
    final percent = (ratio * 100).round();

    final isHigh = percent >= 75;
    final isMedium = percent >= 45 && percent < 75;
    final statusLabel = isHigh
        ? 'High Readiness'
        : isMedium
            ? 'Moderate Readiness'
            : 'Critical Action Needed';
    final statusColor = isHigh
        ? AppConstants.statusSuccess
        : isMedium
            ? AppConstants.statusWarning
            : AppConstants.statusDanger;

    final missingActions = <AssessmentQuestion>[];
    final priorityImprovements = <AssessmentQuestion>[];

    for (final q in questions) {
      final selected = answers[q.id];
      final points = selected?.points ?? 0;
      if (points < 2) {
        missingActions.add(q);
      }
      if (points == 0) {
        priorityImprovements.add(q);
      }
    }

    // If no 0-point critical gaps exist, highlight partial (1-pt) items as improvements.
    if (priorityImprovements.isEmpty && missingActions.isNotEmpty) {
      priorityImprovements.addAll(missingActions.take(2));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Assessment Results')),
      body: ResponsiveContainer(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppConstants.spaceLg,
            AppConstants.spaceSm,
            AppConstants.spaceLg,
            AppConstants.space2xl,
          ),
          children: [
            // Score & Readiness Status Hero Card
            Container(
              padding: const EdgeInsets.all(AppConstants.space2xl),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    AppConstants.navyDeep,
                    AppConstants.navyPrimary,
                    AppConstants.skyBlue,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppConstants.radiusXl),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      StatusBadge(
                        label: statusLabel,
                        color: AppConstants.pureWhite,
                        icon: Icons.verified_rounded,
                      ),
                      const Spacer(),
                      Text(
                        '$earnedPoints / $maxPoints pts',
                        style: const TextStyle(
                          color: AppConstants.skyBlueTint,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spaceLg),
                  Row(
                    children: [
                      SizedBox(
                        width: 74,
                        height: 74,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CircularProgressIndicator(
                              value: ratio,
                              strokeWidth: 7,
                              backgroundColor:
                                  AppConstants.pureWhite.withValues(alpha: 0.2),
                              color: AppConstants.pureWhite,
                            ),
                            Text(
                              '$percent%',
                              style: const TextStyle(
                                color: AppConstants.pureWhite,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppConstants.spaceLg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$percent% Preparedness Completion',
                              style: const TextStyle(
                                color: AppConstants.pureWhite,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              missingActions.isEmpty
                                  ? 'All 7 emergency domains meet full readiness standards.'
                                  : '${missingActions.length} domain(s) need follow-up action.',
                              style: TextStyle(
                                color: AppConstants.pureWhite
                                    .withValues(alpha: 0.85),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spaceXl),

            // Priority Improvements
            const SectionHeader(title: 'Priority Improvements'),
            const SizedBox(height: AppConstants.spaceSm),
            if (priorityImprovements.isEmpty)
              SupplyCard(
                child: Row(
                  children: [
                    Icon(Icons.check_circle_rounded, color: statusColor),
                    const SizedBox(width: AppConstants.spaceMd),
                    const Expanded(
                      child: Text(
                        'No critical gaps detected. Keep supplies rotated and contacts updated.',
                      ),
                    ),
                  ],
                ),
              )
            else
              for (final q in priorityImprovements) ...[
                SupplyCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: (answers[q.id]?.points == 0
                                  ? AppConstants.statusDanger
                                  : AppConstants.statusWarning)
                              .withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          q.icon,
                          size: 20,
                          color: answers[q.id]?.points == 0
                              ? AppConstants.statusDanger
                              : AppConstants.statusWarning,
                        ),
                      ),
                      const SizedBox(width: AppConstants.spaceMd),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    q.domain,
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                ),
                                StatusBadge(
                                  label: answers[q.id]?.points == 0
                                      ? 'Critical'
                                      : 'Improve',
                                  color: answers[q.id]?.points == 0
                                      ? AppConstants.statusDanger
                                      : AppConstants.statusWarning,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              q.prompt,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.spaceSm),
              ],

            const SizedBox(height: AppConstants.spaceLg),

            // Missing Preparedness Actions
            const SectionHeader(title: 'Missing Preparedness Actions'),
            const SizedBox(height: AppConstants.spaceSm),
            if (missingActions.isEmpty)
              const SupplyCard(
                child: Text('All 7 assessment domains are fully ready.'),
              )
            else
              SupplyCard(
                child: Column(
                  children: [
                    for (var i = 0; i < missingActions.length; i++) ...[
                      Row(
                        children: [
                          const Icon(
                            Icons.radio_button_unchecked_rounded,
                            size: 18,
                            color: AppConstants.skyBlue,
                          ),
                          const SizedBox(width: AppConstants.spaceMd),
                          Expanded(
                            child: Text(
                              'Upgrade ${missingActions[i].domain} (Current: ${answers[missingActions[i].id]?.label ?? "Unanswered"})',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                      if (i < missingActions.length - 1)
                        const Divider(height: AppConstants.spaceLg),
                    ],
                  ],
                ),
              ),

            const SizedBox(height: AppConstants.space2xl),

            // Generate Follow-Up Checklist + Retake
            FilledButton.icon(
              onPressed: () {
                final provider = SupplyShareScope.of(context);
                final followUps = missingActions
                    .map(
                      (q) => ChecklistItem(
                        id: 'chk-followup-${q.id}-${DateTime.now().millisecondsSinceEpoch}',
                        title: 'Action: Upgrade ${q.domain}',
                        category: q.domain,
                        checked: false,
                        isPriority: (answers[q.id]?.points ?? 0) == 0,
                      ),
                    )
                    .toList();
                final added = provider.generateFollowUpChecklist(followUps);
                Navigator.of(context).pop();
                onChecklistGenerated?.call();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      added > 0
                          ? 'Added $added follow-up item(s) to your Preparedness Checklist.'
                          : 'Follow-up checklist is already up to date.',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.playlist_add_check_rounded),
              label: const Text('Generate Follow-Up Checklist'),
            ),
            const SizedBox(height: AppConstants.spaceSm),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                onRetake();
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retake Assessment'),
            ),
          ],
        ),
      ),
    );
  }
}
