class UserModel {
  final String id;
  final String name;
  final String email;
  final String? imageUrl;
  final List<String> favouriteEventsIds;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.imageUrl,
    required this.favouriteEventsIds,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'] as String,
    name: json['name'] as String,
    email: json['email'] as String,
    imageUrl: json['imageUrl'] as String?,
    favouriteEventsIds:
        (json['favouriteEventsIds'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'imageUrl': imageUrl,
    'favouriteEventsIds': favouriteEventsIds,
  };
}
