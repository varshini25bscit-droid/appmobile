import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../data/assessment_questions_data.dart';
import '../providers/supply_share_provider.dart';
import '../screens/assessment_results_screen.dart';
import '../screens/requests_screen.dart';
import '../widgets/responsive_container.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';
import '../widgets/supply_card.dart';

/// Structured 7-domain disaster preparedness assessment with answer selection and submission.
class AssessmentScreen extends StatefulWidget {
  const AssessmentScreen({super.key, this.onNavigateChecklist});

  final VoidCallback? onNavigateChecklist;

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  final _scrollController = ScrollController();
  final Map<String, AssessmentOption> _answers = {};
  bool _submitted = false;
  bool _showValidationHint = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  List<AssessmentQuestion> get _questions => AssessmentQuestionsData.questions;
  int get _answeredCount => _answers.length;
  int get _maxPoints => _questions.length * 2;
  int get _earnedPoints =>
      _answers.values.fold<int>(0, (sum, opt) => sum + opt.points);
  double get _scoreRatio => _maxPoints == 0 ? 0 : _earnedPoints / _maxPoints;

  void _selectOption(String questionId, AssessmentOption option) {
    setState(() {
      _answers[questionId] = option;
      _showValidationHint = false;
      if (_submitted) _submitted = false;
    });
  }

  void _submitAssessment() {
    if (_answeredCount < _questions.length) {
      setState(() => _showValidationHint = true);
      return;
    }
    setState(() {
      _submitted = true;
      _showValidationHint = false;
    });
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AssessmentResultsScreen(
          answers: Map<String, AssessmentOption>.from(_answers),
          onRetake: _resetAssessment,
          onChecklistGenerated: widget.onNavigateChecklist,
        ),
      ),
    );
  }

  void _resetAssessment() {
    setState(() {
      _answers.clear();
      _submitted = false;
      _showValidationHint = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = SupplyShareScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final percent = (_scoreRatio * 100).round();
    final progress = _questions.isEmpty ? 0.0 : _answeredCount / _questions.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Readiness Assessment'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppConstants.spaceSm),
            child: TextButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const RequestsScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.sos_rounded, size: 18),
              label: Text('Requests (${provider.activeRequestsCount})'),
            ),
          ),
        ],
      ),
      body: ResponsiveContainer(
        child: ListView(
          controller: _scrollController,
          padding: const EdgeInsets.fromLTRB(
            AppConstants.spaceLg,
            AppConstants.spaceSm,
            AppConstants.spaceLg,
            AppConstants.space2xl,
          ),
          children: [
            // Header Progress Banner
            Container(
              padding: const EdgeInsets.all(AppConstants.spaceXl),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppConstants.navyDeep, AppConstants.navyPrimary, AppConstants.skyBlue],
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
                      const Icon(
                        Icons.analytics_rounded,
                        color: AppConstants.skyBlueTint,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'PREPAREDNESS ASSESSMENT',
                        style: TextStyle(
                          color: AppConstants.skyBlueTint,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const Spacer(),
                      StatusBadge(
                        label: '$_answeredCount / ${_questions.length} Answered',
                        color: AppConstants.pureWhite,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spaceMd),
                  Text(
                    _submitted
                        ? 'Readiness Score: $percent%'
                        : 'Evaluate 7 Core Emergency Domains',
                    style: const TextStyle(
                      color: AppConstants.pureWhite,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceMd),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: _submitted ? _scoreRatio : progress,
                      minHeight: 8,
                      backgroundColor: AppConstants.pureWhite.withValues(alpha: 0.25),
                      color: AppConstants.pureWhite,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spaceLg),

            if (_submitted) ...[
              _AssessmentResultCard(
                percent: percent,
                onRetake: _resetAssessment,
              ),
              const SizedBox(height: AppConstants.spaceLg),
            ],

            const SectionHeader(title: 'Assessment Questions'),
            const SizedBox(height: AppConstants.spaceSm),

            for (var i = 0; i < _questions.length; i++) ...[
              _QuestionCard(
                index: i + 1,
                question: _questions[i],
                selectedOption: _answers[_questions[i].id],
                onSelect: (opt) => _selectOption(_questions[i].id, opt),
              ),
              const SizedBox(height: AppConstants.spaceMd),
            ],

            if (_showValidationHint)
              Padding(
                padding: const EdgeInsets.only(bottom: AppConstants.spaceMd),
                child: Text(
                  'Please answer all ${_questions.length} questions before submitting (${_questions.length - _answeredCount} remaining).',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.error,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),

            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _submitAssessment,
                    icon: const Icon(Icons.task_alt_rounded),
                    label: const Text('Submit Assessment'),
                  ),
                ),
                if (_answeredCount > 0) ...[
                  const SizedBox(width: AppConstants.spaceSm),
                  OutlinedButton(
                    onPressed: _resetAssessment,
                    child: const Text('Reset'),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.index,
    required this.question,
    required this.selectedOption,
    required this.onSelect,
  });

  final int index;
  final AssessmentQuestion question;
  final AssessmentOption? selectedOption;
  final ValueChanged<AssessmentOption> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SupplyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppConstants.skyBlue.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(question.icon, size: 18, color: colors.primary),
              ),
              const SizedBox(width: AppConstants.spaceMd),
              Expanded(
                child: Text(
                  '$index. ${question.domain}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (selectedOption != null)
                const Icon(
                  Icons.check_circle_rounded,
                  size: 18,
                  color: AppConstants.statusSuccess,
                ),
            ],
          ),
          const SizedBox(height: AppConstants.spaceSm),
          Text(
            question.prompt,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSurface,
                ),
          ),
          const SizedBox(height: AppConstants.spaceMd),
          Wrap(
            spacing: AppConstants.spaceSm,
            runSpacing: AppConstants.spaceSm,
            children: [
              for (final option in question.options)
                ChoiceChip(
                  label: Text(option.label),
                  selected: selectedOption?.id == option.id,
                  onSelected: (_) => onSelect(option),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AssessmentResultCard extends StatelessWidget {
  const _AssessmentResultCard({
    required this.percent,
    required this.onRetake,
  });

  final int percent;
  final VoidCallback onRetake;

  @override
  Widget build(BuildContext context) {
    final isHigh = percent >= 75;
    final isMedium = percent >= 45 && percent < 75;
    final badgeColor = isHigh
        ? AppConstants.statusSuccess
        : isMedium
            ? AppConstants.statusWarning
            : AppConstants.statusDanger;
    final tierTitle = isHigh
        ? 'High Emergency Readiness'
        : isMedium
            ? 'Moderate Readiness — Gaps Detected'
            : 'Critical Gaps — Immediate Action Needed';
    final advice = isHigh
        ? 'Your household or shelter meets core 72-hour preparedness standards. Keep supplies rotated and contacts updated.'
        : isMedium
            ? 'Focus on restocking low-scoring domains such as backup communication, water reserves, or evacuation routes.'
            : 'Prioritize potable water, first-aid kits, and offline emergency contacts immediately using SupplyShare resources.';

    return SupplyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusBadge(
                label: '$percent% Readiness',
                color: badgeColor,
                icon: Icons.verified_rounded,
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: onRetake,
                icon: const Icon(Icons.refresh_rounded, size: 17),
                label: const Text('Retake'),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spaceSm),
          Text(
            tierTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            advice,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
