import 'dart:convert';

class BookModel {
  final String id;
  final String title;
  final String author;
  final String isbn;
  final int quantity;
  final bool isIssued;

  BookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.isbn,
    required this.quantity,
    this.isIssued = false,
  });

  BookModel copyWith({
    String? id,
    String? title,
    String? author,
    String? isbn,
    int? quantity,
    bool? isIssued,
  }) {
    return BookModel(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      isbn: isbn ?? this.isbn,
      quantity: quantity ?? this.quantity,
      isIssued: isIssued ?? this.isIssued,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'isbn': isbn,
      'quantity': quantity,
      'isIssued': isIssued,
    };
  }

  factory BookModel.fromMap(Map<String, dynamic> map) {
    return BookModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      author: map['author'] ?? '',
      isbn: map['isbn'] ?? '',
      quantity: map['quantity']?.toInt() ?? 0,
      isIssued: map['isIssued'] ?? false,
    );
  }

  String toJson() => json.encode(toMap());

  factory BookModel.fromJson(String source) =>
      BookModel.fromMap(json.decode(source));
}
