import 'dart:convert';

import '../../core/storage/secure_store.dart';

class TrustedAdult {
  const TrustedAdult({
    required this.id,
    required this.name,
    required this.relationship,
    this.contact,
  });

  final String id;
  final String name;
  final String relationship;
  final String? contact;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'relationship': relationship,
    if (contact != null && contact!.isNotEmpty) 'contact': contact,
  };

  factory TrustedAdult.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final relationship = json['relationship'];
    final contact = json['contact'];
    if (id is! String ||
        name is! String ||
        relationship is! String ||
        (contact != null && contact is! String)) {
      throw const FormatException('A trusted-adult record is invalid.');
    }
    return TrustedAdult(
      id: id,
      name: name,
      relationship: relationship,
      contact: contact as String?,
    );
  }
}

class TrustedAdultsData {
  const TrustedAdultsData({required this.revision, required this.adults});

  final int revision;
  final List<TrustedAdult> adults;
}

class TrustedAdultsRepository {
  TrustedAdultsRepository({SecureStore? storage})
    : _storage = storage ?? FlutterSecureStore();

  static const _key = 'trusted_adults_v1';
  static const _legacyKey = 'trusted_adults';
  static Future<void> _writeQueue = Future<void>.value();
  final SecureStore _storage;

  Future<TrustedAdultsData> load() async {
    final raw = await _storage.read(key: _key);
    if (raw == null) {
      final legacy = await _storage.read(key: _legacyKey);
      if (legacy == null) {
        return const TrustedAdultsData(revision: 0, adults: []);
      }
      final decodedLegacy = jsonDecode(legacy);
      if (decodedLegacy is! List<dynamic>) {
        throw const FormatException(
          'Legacy trusted-adult data is invalid and has been preserved.',
        );
      }
      final adults = decodedLegacy
          .map((item) {
            if (item is! Map<String, dynamic>) {
              throw const FormatException(
                'A legacy trusted-adult record is invalid.',
              );
            }
            return TrustedAdult.fromJson(item);
          })
          .toList(growable: false);
      const migratedRevision = 1;
      await _storage.write(
        key: _key,
        value: jsonEncode({
          'version': 1,
          'revision': migratedRevision,
          'adults': adults.map((adult) => adult.toJson()).toList(),
        }),
      );
      await _storage.delete(key: _legacyKey);
      return TrustedAdultsData(revision: migratedRevision, adults: adults);
    }
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic> ||
        decoded['version'] != 1 ||
        decoded['revision'] is! int ||
        decoded['adults'] is! List<dynamic>) {
      throw const FormatException(
        'Trusted-adult data is damaged or uses an unsupported format.',
      );
    }
    final adults = (decoded['adults'] as List<dynamic>)
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const FormatException('A trusted-adult record is invalid.');
          }
          return TrustedAdult.fromJson(item);
        })
        .toList(growable: false);
    return TrustedAdultsData(
      revision: decoded['revision'] as int,
      adults: adults,
    );
  }

  Future<TrustedAdultsData> save({
    required List<TrustedAdult> adults,
    required int expectedRevision,
  }) {
    final operation = _writeQueue.then((_) async {
      final latest = await load();
      if (latest.revision != expectedRevision) {
        throw StateError(
          'Trusted-adult information changed while editing. Reload before saving.',
        );
      }
      final updated = TrustedAdultsData(
        revision: latest.revision + 1,
        adults: List.unmodifiable(adults),
      );
      await _storage.write(
        key: _key,
        value: jsonEncode({
          'version': 1,
          'revision': updated.revision,
          'adults': updated.adults.map((adult) => adult.toJson()).toList(),
        }),
      );
      return updated;
    });
    _writeQueue = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return operation;
  }
}
