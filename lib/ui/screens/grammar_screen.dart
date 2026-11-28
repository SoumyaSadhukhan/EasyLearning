import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/grammar_model.dart';
import '../../logic/providers/grammar_provider.dart';
import 'lesson_screen.dart';

/// Screen listing 8 core Parts of Speech topics with completion status.
class GrammarScreen extends StatefulWidget {
  const GrammarScreen({super.key});

  @override
  State<GrammarScreen> createState() => _GrammarScreenState();
}

class _GrammarScreenState extends State<GrammarScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GrammarProvider>().loadTopics();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Color _parseColor(String hex) {
    try {
      final buffer = StringBuffer();
      if (hex.length == 7) buffer.write('ff');
      buffer.write(hex.replaceFirst('#', ''));
      return Color(int.parse(buffer.toString(), radix: 16));
    } catch (_) {
      return AppConstants.primaryBlue;
    }
  }

  IconData _getTopicIcon(String iconName) {
    switch (iconName.toLowerCase()) {
      case 'person':
        return Icons.person_rounded;
      case 'group':
        return Icons.group_rounded;
      case 'directions_run':
        return Icons.directions_run_rounded;
      case 'star':
        return Icons.star_rounded;
      case 'flash_on':
        return Icons.flash_on_rounded;
      case 'place':
        return Icons.place_rounded;
      case 'link':
        return Icons.link_rounded;
      case 'article':
      default:
        return Icons.article_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final grammarProvider = context.watch<GrammarProvider>();
    final topics = grammarProvider.filteredTopics;
    final completedIds = grammarProvider.completedLessonIds;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Grammar Topics'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search Input Field
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search grammar topics...',
                  prefixIcon: const Icon(Icons.search_rounded,
                      color: AppConstants.textMuted),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 20),
                          onPressed: () {
                            _searchController.clear();
                            grammarProvider.setSearchQuery('');
                          },
                        )
                      : null,
                ),
                onChanged: (q) => grammarProvider.setSearchQuery(q),
              ),
            ),

            // Topics Grid
            Expanded(
              child: grammarProvider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : topics.isEmpty
                      ? const Center(
                          child: Text(
                            'No grammar topics found.',
                            style: TextStyle(
                              color: AppConstants.textMuted,
                              fontSize: 15,
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 8),
                          itemCount: topics.length,
                          itemBuilder: (context, index) {
                            final topic = topics[index];
                            final isCompleted =
                                completedIds.contains(topic.id);
                            final topicColor = _parseColor(topic.color);

                            return _buildTopicCard(
                              context,
                              topic: topic,
                              isCompleted: isCompleted,
                              color: topicColor,
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopicCard(
    BuildContext context, {
    required GrammarTopicModel topic,
    required bool isCompleted,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => LessonScreen(topic: topic),
            ),
          );
        },
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: color.withAlpha(30),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  _getTopicIcon(topic.icon),
                  color: color,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            topic.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppConstants.textDark,
                            ),
                          ),
                        ),
                        if (isCompleted)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F8F0),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.check_circle_rounded,
                                    size: 14, color: AppConstants.grassGreen),
                                SizedBox(width: 4),
                                Text(
                                  'Done',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppConstants.grassGreen,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      topic.summary,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppConstants.textMuted,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: AppConstants.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
