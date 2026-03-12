class Event {
  final String id;
  final String title;
  final String? description;
  final String? creatorId;
  final String? universityId;
  final String? clubId;
  final String? location;
  final DateTime eventDate;
  final int? maxAttendees;
  final bool isAttending;
  final DateTime createdAt;

  const Event({
    required this.id,
    required this.title,
    this.description,
    this.creatorId,
    this.universityId,
    this.clubId,
    this.location,
    required this.eventDate,
    this.maxAttendees,
    this.isAttending = false,
    required this.createdAt,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'] as String? ?? json['_id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      creatorId: json['creator_id'] as String?,
      universityId: json['university_id'] as String?,
      clubId: json['club_id'] as String?,
      location: json['location'] as String?,
      eventDate: json['event_date'] != null
          ? DateTime.parse(json['event_date'] as String)
          : DateTime.now(),
      maxAttendees: json['max_attendees'] as int?,
      isAttending: json['is_attending'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'creator_id': creatorId,
        'university_id': universityId,
        'club_id': clubId,
        'location': location,
        'event_date': eventDate.toIso8601String(),
        'max_attendees': maxAttendees,
        'is_attending': isAttending,
        'created_at': createdAt.toIso8601String(),
      };

  Event copyWith({bool? isAttending}) => Event(
        id: id,
        title: title,
        description: description,
        creatorId: creatorId,
        universityId: universityId,
        clubId: clubId,
        location: location,
        eventDate: eventDate,
        maxAttendees: maxAttendees,
        isAttending: isAttending ?? this.isAttending,
        createdAt: createdAt,
      );
}
