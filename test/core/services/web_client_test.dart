import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:memora/core/services/web_client.dart';
import 'package:memora/core/services/web_exception.dart';

import '../../helpers/music_host.dart';

void main() {
  group('WebClient', () {
    late MusicHost host;
    late WebClient web;

    setUp(() async {
      host = await MusicHost.start();
      web = WebClient();
    });

    tearDown(() async {
      web.dispose();
      await host.stop();
    });

    Matcher failsWith(int? status) => throwsA(
      isA<WebException>().having((it) => it.status, 'status', status),
    );

    test('should say that there is nothing at the address', () async {
      await expectLater(
        web.read(Uri.parse(host.address('/none'))),
        failsWith(HttpStatus.notFound),
      );
    });

    test('should keep the status the host answered', () async {
      host.statuses['/broken'] = HttpStatus.internalServerError;

      await expectLater(
        web.read(Uri.parse(host.address('/broken'))),
        failsWith(HttpStatus.internalServerError),
      );
    });

    test('should have no status when the host is not reached', () async {
      final address = Uri.parse(host.address('/none'));
      await host.stop();

      await expectLater(web.read(address), failsWith(null));
    });
  });
}
