import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reviso/features/review/application/review_session.dart';
import 'package:reviso/shared/editorial.dart';

class ReviewScreen extends ConsumerWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(reviewProvider);
    final controller = ref.read(reviewProvider.notifier);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 800;
        final review = _ReviewCard(session: session, controller: controller);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const PageHeading('Flashcard review'),
            const SizedBox(height: 8),
            const Text('Sample review · Ratings apply to this session only'),
            const SizedBox(height: 24),
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: EditorialPanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SectionTitle('Your decks'),
                          for (final (index, deck) in sampleDecks.indexed)
                            ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              title: Text(deck.title),
                              subtitle: Text(
                                '${deck.subject} · ${deck.cards.length} cards',
                              ),
                              selected: index == session.deckIndex,
                              selectedTileColor: Theme.of(
                                context,
                              ).colorScheme.primaryContainer,
                              onTap: () => controller.selectDeck(index),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(flex: 7, child: review),
                ],
              )
            else ...[
              PopupMenuButton<int>(
                tooltip: 'Choose sample deck',
                onSelected: controller.selectDeck,
                itemBuilder: (_) => [
                  for (final (index, deck) in sampleDecks.indexed)
                    PopupMenuItem(value: index, child: Text(deck.title)),
                ],
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('Choose sample deck  ▾'),
                ),
              ),
              review,
            ],
          ],
        );
      },
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.session, required this.controller});

  final ReviewState session;
  final ReviewController controller;

  @override
  Widget build(BuildContext context) {
    final deck = session.deck;
    final card = deck.cards[session.cardIndex];
    final reviewed = session.ratings.length;
    final count = deck.cards.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(deck.subject, style: Theme.of(context).textTheme.labelMedium),
        SectionTitle(deck.title),
        Text('$reviewed of $count cards rated'),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: reviewed / count,
          semanticsLabel: 'Review progress',
          minHeight: 6,
        ),
        const SizedBox(height: 20),
        if (session.complete)
          EditorialPanel(
            highlight: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionTitle('Session complete'),
                Text('You rated all $count cards.'),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: controller.restart,
                  child: const Text('Review again'),
                ),
              ],
            ),
          )
        else ...[
          EditorialPanel(
            radius: 20,
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Question ${session.cardIndex + 1} of $count'),
                const SizedBox(height: 20),
                SectionTitle(card.question),
                if (session.revealed) ...[
                  const Divider(),
                  const SizedBox(height: 16),
                  Text(card.answer),
                  const SizedBox(height: 16),
                ],
                OutlinedButton(
                  onPressed: controller.toggleAnswer,
                  child: Text(
                    session.revealed ? 'Hide answer' : 'Reveal answer',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            runSpacing: 8,
            children: [
              TextButton.icon(
                onPressed: session.cardIndex > 0
                    ? () => controller.move(-1)
                    : null,
                icon: const Icon(Icons.arrow_back, size: 18),
                label: const Text('Previous'),
              ),
              TextButton.icon(
                onPressed: session.cardIndex + 1 < count
                    ? () => controller.move(1)
                    : null,
                icon: const Icon(Icons.arrow_forward, size: 18),
                label: const Text('Next card'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const SectionTitle('Rate your recall'),
          if (!session.revealed)
            const Text('Reveal the answer to rate this card.'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (rating, label) in const [
                (RecallRating.again, 'Again'),
                (RecallRating.hard, 'Hard'),
                (RecallRating.good, 'Good'),
                (RecallRating.easy, 'Easy'),
              ])
                OutlinedButton(
                  onPressed: session.revealed
                      ? () => controller.rate(rating)
                      : null,
                  child: Text(label),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
