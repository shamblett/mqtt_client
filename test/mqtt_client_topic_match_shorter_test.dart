import 'dart:async';

import 'package:mqtt_client/mqtt_client.dart';
import 'package:test/test.dart';

void main() {
  test('A topic shorter than the filter does not match', () {
    for (final (filter, topic) in [
      ('finance/stock', 'finance'),
      ('+/stock', 'finance'),
      ('finance/stock/#', 'finance'),
    ]) {
      expect(
        SubscriptionTopic(filter).matches(PublicationTopic(topic)),
        isFalse,
        reason: '$filter $topic',
      );
    }
    expect(
      SubscriptionTopic('finance/#').matches(PublicationTopic('finance')),
      isTrue,
    );
  });

  test('A shorter topic does not drop the other messages of a batch', () {
    final updates = StreamController<List<MqttReceivedMessage<MqttMessage>>>(
      sync: true,
    );
    final received = <String>[];
    MqttClientTopicFilter('finance/stock', updates.stream).updates.listen(
      (messages) => received.addAll(messages.map((m) => m.topic)),
    );

    updates.add([
      MqttReceivedMessage<MqttMessage>('finance/stock', MqttPublishMessage()),
      MqttReceivedMessage<MqttMessage>('finance', MqttPublishMessage()),
    ]);

    expect(received, ['finance/stock']);
  });
}
