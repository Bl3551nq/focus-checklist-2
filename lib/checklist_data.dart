import 'package:flutter/material.dart';

class ChecklistItem {
  final String text;
  final String category;
  final Color color;
  const ChecklistItem({required this.text, required this.category, required this.color});
}

class Category {
  final String id;
  final String label;
  final Color color;
  bool active;
  List<String> tasks;

  Category({
    required this.id,
    required this.label,
    required this.color,
    required this.active,
    required this.tasks,
  });
}

final List<Category> categories = [
  Category(
    id: 'premarket',
    label: 'Pre-Market',
    color: const Color(0xFFFFA032),
    active: true,
    tasks: ['Check overnight news', 'Review economic calendar', 'Mark key S/R levels', 'Set entry alerts'],
  ),
  Category(
    id: 'analysis',
    label: 'Analysis',
    color: const Color(0xFF8200FF),
    active: true,
    tasks: ['1H candlestick review', '4H structure check', 'Confirm daily bias', 'Check weekly trend'],
  ),
  Category(
    id: 'risk',
    label: 'Risk',
    color: const Color(0xFFDC3250),
    active: false,
    tasks: ['Define risk per trade', 'Set daily loss limit', 'Check margin level', 'Review open P&L'],
  ),
  Category(
    id: 'session',
    label: 'Session',
    color: const Color(0xFF00AADC),
    active: false,
    tasks: ['Enable Do Not Disturb', 'Close social media', 'Open trade journal', 'Start focus timer'],
  ),
  Category(
    id: 'review',
    label: 'Review',
    color: const Color(0xFF32C36E),
    active: false,
    tasks: ["Log today's trades", 'Calculate net P&L', 'Note key mistakes', 'Rate your discipline'],
  ),
];

List<ChecklistItem> buildQueue() {
  final List<ChecklistItem> queue = [];
  for (final cat in categories) {
    if (cat.active) {
      for (final task in cat.tasks) {
        queue.add(ChecklistItem(text: task, category: cat.label, color: cat.color));
      }
    }
  }
  return queue;
}
