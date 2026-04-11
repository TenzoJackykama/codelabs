import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Lightweight calendar event model for list rendering and local caching.
class CalendarEvent {
  CalendarEvent({
    required this.id,
    required this.title,
    this.description,
    this.start,
    this.end,
  });

  final String id;
  final String title;
  final String? description;
  final DateTime? start;
  final DateTime? end;

  factory CalendarEvent.fromGoogleJson(Map<String, dynamic> json) {
    final startRaw = (json['start'] as Map<String, dynamic>?) ?? const {};
    final endRaw = (json['end'] as Map<String, dynamic>?) ?? const {};

    return CalendarEvent(
      id: json['id'] as String? ?? '',
      title: json['summary'] as String? ?? '(no title)',
      description: json['description'] as String?,
      start: _parseGoogleDate(startRaw),
      end: _parseGoogleDate(endRaw),
    );
  }

  static DateTime? _parseGoogleDate(Map<String, dynamic> json) {
    final dateTimeValue = json['dateTime'] as String?;
    if (dateTimeValue != null) {
      return DateTime.tryParse(dateTimeValue)?.toLocal();
    }

    final dateValue = json['date'] as String?;
    if (dateValue != null) {
      return DateTime.tryParse(dateValue)?.toLocal();
    }

    return null;
  }
}

typedef AccessTokenProvider = Future<String> Function();

class CalendarEventDraft {
  const CalendarEventDraft({
    required this.title,
    required this.start,
    required this.end,
    this.description,
  });

  final String title;
  final DateTime start;
  final DateTime end;
  final String? description;
}

class CalendarEventTimeUpdate {
  const CalendarEventTimeUpdate({required this.start, required this.end});

  final DateTime start;
  final DateTime end;
}

class SyncState {
  const SyncState({
    required this.isSyncing,
    required this.lastSyncedAt,
    required this.lastError,
  });

  final bool isSyncing;
  final DateTime? lastSyncedAt;
  final Object? lastError;
}

/// Pulls events from Google Calendar API and keeps them in sync.
class CalendarSyncService {
  CalendarSyncService({
    required this.calendarId,
    required this.accessTokenProvider,
    this.baseUrl = 'https://www.googleapis.com/calendar/v3',
    this.defaultWindow = const Duration(days: 30),
  });

  final String calendarId;
  final String baseUrl;
  final Duration defaultWindow;
  final AccessTokenProvider accessTokenProvider;

  final StreamController<List<CalendarEvent>> _eventsController =
      StreamController<List<CalendarEvent>>.broadcast();
  final StreamController<SyncState> _stateController =
      StreamController<SyncState>.broadcast();

  StreamSubscription<void>? _externalTriggerSub;
  Timer? _intervalTimer;

  bool _isSyncing = false;
  bool _syncQueued = false;
  DateTime? _lastSyncedAt;
  Object? _lastError;
  DateTime? _syncFrom;
  DateTime? _syncTo;
  List<CalendarEvent> _cachedEvents = const [];

  Stream<List<CalendarEvent>> get eventsStream => _eventsController.stream;
  Stream<SyncState> get syncStateStream => _stateController.stream;
  List<CalendarEvent> get cachedEvents => List.unmodifiable(_cachedEvents);

  void setSyncWindow({required DateTime from, required DateTime to}) {
    _syncFrom = from;
    _syncTo = to;
  }

  Future<List<CalendarEvent>> loadEvents({DateTime? from, DateTime? to}) async {
    final now = DateTime.now();
    final lowerBound = from ?? now;
    final upperBound = to ?? now.add(defaultWindow);

    return _fetchEvents(lowerBound, upperBound);
  }

  void startAutoSync({
    Duration interval = const Duration(minutes: 15),
    Stream<void>? externalTriggers,
  }) {
    _intervalTimer?.cancel();
    _intervalTimer = Timer.periodic(interval, (_) {
      syncNow(reason: 'interval');
    });

    _externalTriggerSub?.cancel();
    if (externalTriggers != null) {
      _externalTriggerSub = externalTriggers.listen((_) {
        syncNow(reason: 'event-trigger');
      });
    }
  }

  Future<void> syncNow({String reason = 'manual'}) async {
    if (_isSyncing) {
      _syncQueued = true;
      return;
    }

    do {
      _syncQueued = false;
      _isSyncing = true;
      _publishState();

      try {
        _cachedEvents = await loadEvents(from: _syncFrom, to: _syncTo);
        _lastError = null;
        _lastSyncedAt = DateTime.now();
        _eventsController.add(_cachedEvents);
      } catch (error) {
        _lastError = error;
        _stateController.addError(
          Exception('Calendar sync failed ($reason): $error'),
        );
      } finally {
        _isSyncing = false;
        _publishState();
      }
    } while (_syncQueued);
  }

  Future<CalendarEvent> createEvent(CalendarEventDraft draft) async {
    final token = await accessTokenProvider();
    final uri = Uri.parse(
      '$baseUrl/calendars/${Uri.encodeComponent(calendarId)}/events',
    );

    final client = HttpClient();
    try {
      final request = await client.postUrl(uri);
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.write(
        jsonEncode(<String, dynamic>{
          'summary': draft.title,
          if (draft.description != null && draft.description!.trim().isNotEmpty)
            'description': draft.description,
          'start': <String, String>{
            'dateTime': draft.start.toUtc().toIso8601String(),
          },
          'end': <String, String>{
            'dateTime': draft.end.toUtc().toIso8601String(),
          },
        }),
      );

      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException('Create event failed (${response.statusCode}): $body');
      }

      final payload = jsonDecode(body) as Map<String, dynamic>;
      return CalendarEvent.fromGoogleJson(payload);
    } finally {
      client.close(force: true);
    }
  }

  Future<CalendarEvent> updateEventTime({
    required String eventId,
    required CalendarEventTimeUpdate update,
  }) async {
    final token = await accessTokenProvider();
    final uri = Uri.parse(
      '$baseUrl/calendars/${Uri.encodeComponent(calendarId)}/events/${Uri.encodeComponent(eventId)}',
    );

    final client = HttpClient();
    try {
      final request = await client.patchUrl(uri);
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.write(
        jsonEncode(<String, dynamic>{
          'start': <String, String>{
            'dateTime': update.start.toUtc().toIso8601String(),
          },
          'end': <String, String>{
            'dateTime': update.end.toUtc().toIso8601String(),
          },
        }),
      );

      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException('Update event failed (${response.statusCode}): $body');
      }

      final payload = jsonDecode(body) as Map<String, dynamic>;
      return CalendarEvent.fromGoogleJson(payload);
    } finally {
      client.close(force: true);
    }
  }

  Future<List<CalendarEvent>> _fetchEvents(DateTime from, DateTime to) async {
    final token = await accessTokenProvider();
    final uri = Uri.parse(
      '$baseUrl/calendars/${Uri.encodeComponent(calendarId)}/events',
    ).replace(
      queryParameters: <String, String>{
        'singleEvents': 'true',
        'orderBy': 'startTime',
        'timeMin': from.toUtc().toIso8601String(),
        'timeMax': to.toUtc().toIso8601String(),
      },
    );

    final client = HttpClient();
    try {
      final request = await client.getUrl(uri);
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');

      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException('Calendar API ${response.statusCode}: $body');
      }

      final payload = jsonDecode(body) as Map<String, dynamic>;
      final items = payload['items'] as List<dynamic>? ?? const [];

      return items
          .whereType<Map<String, dynamic>>()
          .map(CalendarEvent.fromGoogleJson)
          .toList(growable: false);
    } finally {
      client.close(force: true);
    }
  }

  void _publishState() {
    _stateController.add(
      SyncState(
        isSyncing: _isSyncing,
        lastSyncedAt: _lastSyncedAt,
        lastError: _lastError,
      ),
    );
  }

  Future<void> dispose() async {
    await _externalTriggerSub?.cancel();
    _intervalTimer?.cancel();
    await _eventsController.close();
    await _stateController.close();
  }
}

