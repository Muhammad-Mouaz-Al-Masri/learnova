import 'package:flutter/material.dart';

class NoteModel {
  final String id;
  final String title;
  final String content;
  final String time;
  final String date;
  final bool isPrivate;
  final bool isAiSummary;
  final Color indicatorColor;
  bool isExpanded;

  NoteModel({
    required this.id,
    required this.title,
    required this.content,
    required this.time,
    required this.date,
    this.isPrivate = true,
    this.isAiSummary = false,
    required this.indicatorColor,
    this.isExpanded = false,
  });
}

class MyNotesProvider extends ChangeNotifier {
  int _selectedFilterIndex = 0;
  String _searchQuery = '';

  final List<String> _filterCategories = ['All', 'Public Only', 'AI Insights'];

  final List<NoteModel> _allNotes = [
    NoteModel(
      id: '1',
      title: 'Intro to Neural Networks',
      content:
          'The key concept here is the backpropagation algorithm which allows neural networks to adjust their weights during training.',
      time: '05:20',
      date: '12 Aug 2026',
      isPrivate: true,
      isAiSummary: false,
      indicatorColor: const Color(0xFF7C3AED),
    ),
    NoteModel(
      id: '2',
      title: 'Advanced State Management',
      content:
          'Consider using Redux Toolkit for complex state, but Context API or Provider is sufficient for moderate apps.',
      time: '14:45',
      date: '10 Aug 2026',
      isPrivate: true,
      isAiSummary: false,
      indicatorColor: const Color(0xFFC4B5FD),
    ),
    NoteModel(
      id: '3',
      title: 'UX Psychology Principles',
      content:
          'AI Summary: Hick\'s Law states that the time it takes to make a decision increases with the number and complexity of choices.',
      time: '09:15',
      date: '05 Aug 2026',
      isPrivate: true,
      isAiSummary: true,
      indicatorColor: const Color(0xFF06B6D4),
    ),
  ];

  // Getters
  int get selectedFilterIndex => _selectedFilterIndex;
  List<String> get filterCategories => _filterCategories;
  int get totalNotesCount => _allNotes.length;

  List<NoteModel> get filteredNotes {
    return _allNotes.where((note) {
      // Filter by Search Query
      final matchesSearch =
          note.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          note.content.toLowerCase().contains(_searchQuery.toLowerCase());

      // Filter by Category
      if (_selectedFilterIndex == 1) {
        return matchesSearch && !note.isPrivate;
      } else if (_selectedFilterIndex == 2) {
        return matchesSearch && note.isAiSummary;
      }

      return matchesSearch;
    }).toList();
  }

  // Actions
  void setFilterIndex(int index) {
    _selectedFilterIndex = index;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void toggleShowMore(String noteId) {
    final index = _allNotes.indexWhere((note) => note.id == noteId);
    if (index != -1) {
      _allNotes[index].isExpanded = !_allNotes[index].isExpanded;
      notifyListeners();
    }
  }
}
