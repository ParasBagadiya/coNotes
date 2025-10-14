class Note {
  String id;
  String title;
  String content;
  String category;
  bool isFavorite;
  DateTime createdAt;
  DateTime updatedAt;

  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    required this.isFavorite,
    required this.createdAt,
    required this.updatedAt,
  });

  static Note createNew(String title, String content, String category) {
    final now = DateTime.now();
    return Note(
      id: now.millisecondsSinceEpoch.toString(),
      title: title.isNotEmpty ? title : 'Untitled',
      content: content.isNotEmpty ? content : '',
      category: category.isNotEmpty ? category : 'Personal',
      isFavorite: false,
      createdAt: now,
      updatedAt: now,
    );
    //update
  }
}
