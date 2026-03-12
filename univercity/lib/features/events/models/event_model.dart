enum EventScope { inUniversity, between }

class Event {
  final String id;
  final String title;
  final String description;
  final String organizerId;
  final String organizerName;
  final String? universityId;
  final String? location;
  final String? imageUrl;
  final DateTime startDate;
  final DateTime endDate;
  final int? maxAttendees;
  final int attendeeCount;
  final bool isAttending;
  final EventScope scope;
  final DateTime createdAt;

  const Event({
    required this.id,
    required this.title,
    required this.description,
    required this.organizerId,
    required this.organizerName,
    this.universityId,
    this.location,
    this.imageUrl,
    required this.startDate,
    required this.endDate,
    this.maxAttendees,
    this.attendeeCount = 0,
    this.isAttending = false,
    this.scope = EventScope.inUniversity,
    required this.createdAt,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'] as String? ?? json['_id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      organizerId: json['organizer_id'] as String? ?? '',
      organizerName: json['organizer_name'] as String? ?? '',
      universityId: json['university_id'] as String?,
      location: json['location'] as String?,
      imageUrl: json['image_url'] as String?,
      startDate: json['start_date'] != null
          ? DateTime.parse(json['start_date'] as String)
          : DateTime.now(),
      endDate: json['end_date'] != null
          ? DateTime.parse(json['end_date'] as String)
          : DateTime.now(),
      maxAttendees: json['max_attendees'] as int?,
      attendeeCount: json['attendee_count'] as int? ?? 0,
      isAttending: json['is_attending'] as bool? ?? false,
      scope: (json['scope'] as String?) == 'between'
          ? EventScope.between
          : EventScope.inUniversity,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'organizer_id': organizerId,
        'organizer_name': organizerName,
        'university_id': universityId,
        'location': location,
        'image_url': imageUrl,
        'start_date': startDate.toIso8601String(),
        'end_date': endDate.toIso8601String(),
        'max_attendees': maxAttendees,
        'attendee_count': attendeeCount,
        'is_attending': isAttending,
        'scope': scope == EventScope.between ? 'between' : 'in_university',
        'created_at': createdAt.toIso8601String(),
      };

  Event copyWith({int? attendeeCount, bool? isAttending}) => Event(
        id: id,
        title: title,
        description: description,
        organizerId: organizerId,
        organizerName: organizerName,
        universityId: universityId,
        location: location,
        imageUrl: imageUrl,
        startDate: startDate,
        endDate: endDate,
        maxAttendees: maxAttendees,
        attendeeCount: attendeeCount ?? this.attendeeCount,
        isAttending: isAttending ?? this.isAttending,
        scope: scope,
        createdAt: createdAt,
      );
}
