import 'dart:convert';
import 'dart:io';

import 'package:dart_openai/dart_openai.dart';
import 'package:rankt/shared/models/category.dart';
import 'package:rankt/shared/models/rank_item.dart';
import 'package:rankt/shared/models/ranking.dart';
import 'package:rankt/shared/services/ranking_prompt.dart';
import 'package:rankt/shared/utils/logger.dart';

/// Error types for ranking generation.
enum RanktError { networkError, serviceError, invalidPrompt, unknown }

/// Typed exception wrapping a [RanktError] with optional message.
class RanktException implements Exception {
  final RanktError error;
  final String? message;

  const RanktException(this.error, [this.message]);

  @override
  String toString() => 'RanktException($error, $message)';
}

/// Singleton service for OpenAI-powered ranking generation.
class OpenAiService {
  OpenAiService._();
  static final instance = OpenAiService._();

  /// Initialize the OpenAI client with an API key.
  static void initialize(String apiKey) {
    OpenAI.apiKey = apiKey;
    AppLogger.openai.info('Service initialized');
  }

  /// Generate a ranking from the prompt builder fields.
  Future<Ranking> generateFromBuilder(
    RankCategory category,
    int count,
    String criteria,
  ) {
    final userMessage =
        'Generate a ranked list of the top $count ${category.displayName}. '
        'Additional criteria: $criteria';
    AppLogger.openai.info('Builder request — $count ${category.displayName}');
    return _generate(userMessage);
  }

  /// Generate a ranking from a freeform text query.
  Future<Ranking> generateFromFreeform(String query) {
    AppLogger.openai.info('Freeform request — "$query"');
    return _generate(query);
  }

  /// Core generation loop with 1 retry on transient errors.
  Future<Ranking> _generate(String userMessage) async {
    for (int attempt = 0; attempt < 2; attempt++) {
      try {
        AppLogger.openai.info('Attempt ${attempt + 1}/2');

        final completion = await OpenAI.instance.chat.create(
          model: 'gpt-4o-mini',
          responseFormat: {'type': 'json_object'},
          messages: [
            OpenAIChatCompletionChoiceMessageModel(
              role: OpenAIChatMessageRole.system,
              content: [
                OpenAIChatCompletionChoiceMessageContentItemModel.text(
                  rankingSystemPrompt,
                ),
              ],
            ),
            OpenAIChatCompletionChoiceMessageModel(
              role: OpenAIChatMessageRole.user,
              content: [
                OpenAIChatCompletionChoiceMessageContentItemModel.text(
                  userMessage,
                ),
              ],
            ),
          ],
        );

        final rawContent = completion.choices.first.message.content;
        final text = rawContent?.first.text;
        if (text == null || text.isEmpty) {
          throw const RanktException(RanktError.serviceError, 'Empty response');
        }

        AppLogger.openai.info('Response received, parsing JSON...');
        final json = jsonDecode(text) as Map<String, dynamic>;

        // Validation gate — GPT says this isn't a ranking request
        if (json['valid'] != true) {
          final msg =
              json['message'] as String? ??
              "This doesn't look like a ranking request";
          throw RanktException(RanktError.invalidPrompt, msg);
        }

        // Parse items
        final items =
            (json['items'] as List).asMap().entries.map((entry) {
              final item = entry.value as Map<String, dynamic>;
              return RankItem(
                rank: item['rank'] as int? ?? entry.key + 1,
                name: item['name'] as String,
                description: item['description'] as String,
                rating: (item['rating'] as num?)?.toDouble(),
                imageQuery: item['imageQuery'] as String?,
                tags: (item['tags'] as List?)?.cast<String>() ?? [],
                metadata:
                    (item['metadata'] as Map?)?.map(
                      (k, v) => MapEntry(k.toString(), v.toString()),
                    ) ??
                    {},
              );
            }).toList();

        final ranking = Ranking(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: json['title'] as String,
          category: _parseCategory(json['category'] as String?),
          items: items,
          query: userMessage,
          date: DateTime.now(),
        );

        AppLogger.openai.info(
          'Ranking generated: "${ranking.title}" (${items.length} items)',
        );
        return ranking;
      } on RanktException catch (e) {
        // Invalid prompt — don't retry, user needs to fix the query
        if (e.error == RanktError.invalidPrompt) {
          AppLogger.openai.error('Invalid prompt', e);
          rethrow;
        }
        if (attempt == 1) rethrow;
        AppLogger.openai.error('Attempt ${attempt + 1} failed, retrying...', e);
      } on SocketException catch (e) {
        AppLogger.openai.error('Network error', e);
        if (attempt == 1) {
          throw const RanktException(RanktError.networkError);
        }
      } on RequestFailedException catch (e) {
        AppLogger.openai.error('API error (${e.statusCode})', e);
        if (attempt == 1) {
          throw RanktException(RanktError.serviceError, e.message);
        }
      } catch (e) {
        AppLogger.openai.error('Unexpected error', e);
        if (attempt == 1) {
          throw RanktException(RanktError.serviceError, e.toString());
        }
      }
    }

    // Should not reach here, but just in case
    throw const RanktException(RanktError.unknown);
  }

  /// Map a category string from the API response to [RankCategory].
  RankCategory _parseCategory(String? raw) {
    if (raw == null) return RankCategory.general;
    final lower = raw.toLowerCase();
    return RankCategory.values.firstWhere(
      (c) => c.name == lower || c.displayName.toLowerCase() == lower,
      orElse: () => RankCategory.general,
    );
  }

}
