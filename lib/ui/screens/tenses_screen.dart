import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/tense_model.dart';
import '../../logic/providers/tense_provider.dart';
import 'transformation_screen.dart';

/// Screen displaying all 12 English tenses with filter tabs, formulas, and examples.
class TensesScreen extends StatefulWidget {
  const TensesScreen({super.key});

  @override
  State<TensesScreen> createState() => _TensesScreenState();
}

class _TensesScreenState extends State<TensesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TenseProvider>().loadTenses();
    });
  }

  Color _getPeriodColor(String period) {
    switch (period.toLowerCase()) {
      case 'present':
        return AppConstants.primaryBlue;
      case 'past':
        return AppConstants.accentPurple;
      case 'future':
        return AppConstants.grassGreen;
      default:
        return AppConstants.playfulOrange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tenseProvider = context.watch<TenseProvider>();
    final tenses = tenseProvider.filteredTenses;
    final selectedPeriod = tenseProvider.selectedPeriod;

    return Scaffold(
      appBar: AppBar(
        title: const Text('All 12 Tenses'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Period Filter Tabs
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: ['All', 'Present', 'Past', 'Future'].map((period) {
                  final isSelected = selectedPeriod == period;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(period == 'All' ? 'All (12)' : period),
                      selected: isSelected,
                      selectedColor: AppConstants.primaryBlue,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : AppConstants.textDark,
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (_) => tenseProvider.setFilter(period),
                    ),
                  );
                }).toList(),
              ),
            ),

            // Tenses List
            Expanded(
              child: tenseProvider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : tenses.isEmpty
                      ? const Center(
                          child: Text(
                            'No tenses found for this period.',
                            style: TextStyle(color: AppConstants.textMuted),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          itemCount: tenses.length,
                          itemBuilder: (context, index) {
                            final tense = tenses[index];
                            final periodColor =
                                _getPeriodColor(tense.timePeriod);
                            final isMastered = tenseProvider.masteredTenseIds
                                .contains(tense.id);

                            return _buildTenseCard(
                              context,
                              tense: tense,
                              periodColor: periodColor,
                              isMastered: isMastered,
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTenseCard(
    BuildContext context, {
    required TenseModel tense,
    required Color periodColor,
    required bool isMastered,
  }) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Period Chip & Mastered Badge
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: periodColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    tense.timePeriod.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: periodColor,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const Spacer(),
                if (isMastered)
                  const Row(
                    children: [
                      Icon(Icons.stars_rounded,
                          color: AppConstants.sunnyYellow, size: 18),
                      SizedBox(width: 4),
                      Text(
                        'Mastered',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppConstants.grassGreen,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 10),

            // Tense Name & Kid Title
            Text(
              tense.name,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppConstants.textDark,
              ),
            ),
            if (tense.kidTitle.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                tense.kidTitle,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppConstants.textMuted,
                ),
              ),
            ],
            const SizedBox(height: 12),

            // Kid Rule
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(Icons.tips_and_updates_rounded,
                      color: AppConstants.sunnyYellow, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      tense.kidRule,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppConstants.textDark,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Formulas Box
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.black.withAlpha(15)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFormulaRow('(+) Positive:', tense.formulaPositive,
                      AppConstants.grassGreen),
                  const Divider(height: 14),
                  _buildFormulaRow('(-) Negative:', tense.formulaNegative,
                      AppConstants.berryRed),
                  const Divider(height: 14),
                  _buildFormulaRow('(?) Question:',
                      tense.formulaInterrogative, AppConstants.primaryBlue),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Time Clues
            if (tense.timeClues.isNotEmpty) ...[
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: tense.timeClues.map((clue) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0E7FF),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      clue,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF3730A3),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
            ],

            // Action Button: Open in Magic Transformer
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.transform_rounded, size: 18),
                label: const Text('Try in Transformer'),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => TransformationScreen(
                        initialTenseName: tense.name,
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

  Widget _buildFormulaRow(String label, String formula, Color labelColor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 85,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: labelColor,
            ),
          ),
        ),
        Expanded(
          child: Text(
            formula,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppConstants.textDark,
            ),
          ),
        ),
      ],
    );
  }
}
