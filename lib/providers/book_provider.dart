import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/book_model.dart';

class BookProvider extends ChangeNotifier {
  List<BookModel> _books = [];
  bool _isLoading = false;

  List<BookModel> get books => _books;
  bool get isLoading => _isLoading;

  BookProvider() {
    loadBooks();
  }

  Future<void> loadBooks() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Small delay to show loading state
      await Future.delayed(const Duration(milliseconds: 500));
      
      final prefs = await SharedPreferences.getInstance();
      final booksList = prefs.getStringList('books') ?? [];

      _books = booksList.map((source) => BookModel.fromJson(source)).toList();
    } catch (e) {
      print('Error loading books: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _saveBooks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final booksList = _books.map((book) => book.toJson()).toList();
      await prefs.setStringList('books', booksList);
    } catch (e) {
      print('Error saving books: $e');
    }
  }

  Future<void> addBook(BookModel book) async {
    final newBook = book.copyWith(id: const Uuid().v4());
    _books.add(newBook);
    await _saveBooks();
    notifyListeners();
  }

  Future<void> updateBook(BookModel updatedBook) async {
    final index = _books.indexWhere((b) => b.id == updatedBook.id);
    if (index != -1) {
      _books[index] = updatedBook;
      await _saveBooks();
      notifyListeners();
    }
  }

  Future<void> deleteBook(String id) async {
    _books.removeWhere((b) => b.id == id);
    await _saveBooks();
    notifyListeners();
  }

  Future<void> toggleIssueStatus(String id) async {
    final index = _books.indexWhere((b) => b.id == id);
    if (index != -1) {
      _books[index] = _books[index].copyWith(isIssued: !_books[index].isIssued);
      await _saveBooks();
      notifyListeners();
    }
  }

  BookModel? getBookById(String id) {
    try {
      return _books.firstWhere((b) => b.id == id);
    } catch (_) {
      return null;
    }
  }
}
