import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef StudyCard = ({String question, String answer});
typedef StudyDeck = ({String title, String subject, List<StudyCard> cards});

const sampleDecks = <StudyDeck>[
  (
    title: 'Gradient Descent & Backprop',
    subject: 'Machine Learning',
    cards: [
      (
        question: 'Why does L2 regularization discourage large weights?',
        answer:
            'The loss includes a penalty proportional to the sum of squared weights, so large weights increase the loss.',
      ),
      (
        question: 'Why can sigmoid activation lead to vanishing gradients?',
        answer:
            'Its derivatives are at most 0.25. Multiplying them through many layers can make earlier gradients very small.',
      ),
      (
        question: 'What does the learning rate control?',
        answer:
            'It sets the size of each update in the direction of the negative gradient.',
      ),
    ],
  ),
  (
    title: 'TCP Congestion Control',
    subject: 'Computer Networks',
    cards: [
      (
        question: 'What is the congestion window?',
        answer:
            'It limits how much data the sender can transmit before receiving acknowledgments.',
      ),
      (
        question: 'How does slow start grow the congestion window?',
        answer:
            'Each acknowledgment increases the window, so it grows approximately exponentially per round trip.',
      ),
    ],
  ),
  (
    title: 'Design Patterns',
    subject: 'Software Engineering',
    cards: [
      (
        question: 'When is the Strategy pattern useful?',
        answer:
            'It allows callers to choose among interchangeable implementations of an algorithm.',
      ),
      (
        question: 'How does the Observer pattern publish a change?',
        answer:
            'The subject notifies subscribed observers when its state changes.',
      ),
    ],
  ),
];

enum RecallRating { again, hard, good, easy }

class ReviewState {
  const ReviewState({
    this.deckIndex = 0,
    this.cardIndex = 0,
    this.revealed = false,
    this.ratings = const {},
  });

  final int deckIndex;
  final int cardIndex;
  final bool revealed;
  final Map<int, RecallRating> ratings;

  StudyDeck get deck => sampleDecks[deckIndex];
  bool get complete => ratings.length == deck.cards.length;
}

final reviewProvider = NotifierProvider<ReviewController, ReviewState>(
  ReviewController.new,
);

class ReviewController extends Notifier<ReviewState> {
  @override
  ReviewState build() => const ReviewState();

  void selectDeck(int deck) {
    if (deck != state.deckIndex) state = ReviewState(deckIndex: deck);
  }

  void restart() => state = ReviewState(deckIndex: state.deckIndex);

  void toggleAnswer() => state = ReviewState(
    deckIndex: state.deckIndex,
    cardIndex: state.cardIndex,
    revealed: !state.revealed,
    ratings: state.ratings,
  );

  void move(int offset) {
    final index = state.cardIndex + offset;
    if (index < 0 || index >= state.deck.cards.length) return;
    state = ReviewState(
      deckIndex: state.deckIndex,
      cardIndex: index,
      ratings: state.ratings,
    );
  }

  void rate(RecallRating rating) {
    if (!state.revealed || state.complete) return;
    final ratings = Map<int, RecallRating>.unmodifiable({
      ...state.ratings,
      state.cardIndex: rating,
    });
    final count = state.deck.cards.length;
    var next = state.cardIndex;
    for (var offset = 1; offset < count; offset++) {
      final candidate = (state.cardIndex + offset) % count;
      if (!ratings.containsKey(candidate)) {
        next = candidate;
        break;
      }
    }
    state = ReviewState(
      deckIndex: state.deckIndex,
      cardIndex: next,
      ratings: ratings,
    );
  }
}
