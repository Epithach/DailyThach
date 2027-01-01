import 'package:dailythach/core/storage/collection.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sembast/sembast.dart';

import '../helpers/pump_app.dart';

typedef _Note = ({String id, String text});

void main() {
  late Collection<_Note> notes;

  setUp(() async {
    final Database database = await openTestDatabase();
    notes = Collection(
      database,
      'notes',
      idOf: (note) => note.id,
      toJson: (note) => {'id': note.id, 'text': note.text},
      fromJson: (json) =>
          (id: json['id']! as String, text: json['text']! as String),
    );
  });

  test('enregistre, remplace et supprime', () async {
    await notes.save((id: 'a', text: 'un'));
    await notes.save((id: 'a', text: 'deux'));
    expect(await notes.read('a'), (id: 'a', text: 'deux'));

    await notes.delete('a');
    expect(await notes.read('a'), isNull);
  });

  test('prévient après chaque changement', () async {
    final lengths = notes.watchAll().map((items) => items.length);
    final expectation = expectLater(lengths, emitsInOrder([0, 1, 2]));
    await pumpEventQueue();
    await notes.save((id: 'a', text: 'un'));
    await pumpEventQueue();
    await notes.save((id: 'b', text: 'deux'));
    await expectation;
  });
}
