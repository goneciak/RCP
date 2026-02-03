import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:timeline_tile/timeline_tile.dart';
import '../providers/card_provider.dart';
import '../models/card_history.dart';
import '../l10n/app_localizations.dart';

class CardHistoryScreen extends StatefulWidget {
  final String cardId;
  final String cardKey;

  const CardHistoryScreen({
    super.key,
    required this.cardId,
    required this.cardKey,
  });

  @override
  State<CardHistoryScreen> createState() => _CardHistoryScreenState();
}

class _CardHistoryScreenState extends State<CardHistoryScreen> {
  List<CardHistoryEvent> _events = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    
    final provider = Provider.of<CardProvider>(context, listen: false);
    final events = await provider.fetchCardHistory(widget.cardId);
    
    setState(() {
      _events = events;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      appBar: AppBar(
        title: Text('${l10n.details} ${widget.cardKey}'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _events.isEmpty
              ? _buildEmptyState()
              : _buildTimeline(),
    );
  }

  Widget _buildEmptyState() {
    final l10n = AppLocalizations.of(context)!;
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            l10n.noData,
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.noResults,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline() {
    // Sort events by timestamp descending (newest first)
    final sortedEvents = List<CardHistoryEvent>.from(_events)
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: sortedEvents.length,
      itemBuilder: (context, index) {
        final event = sortedEvents[index];
        final isFirst = index == 0;
        final isLast = index == sortedEvents.length - 1;

        return _buildTimelineItem(
          event: event,
          isFirst: isFirst,
          isLast: isLast,
        );
      },
    );
  }

  Widget _buildTimelineItem({
    required CardHistoryEvent event,
    required bool isFirst,
    required bool isLast,
  }) {
    final dateFormat = DateFormat('d MMM yyyy, HH:mm', 'pl_PL');
    final now = DateTime.now();
    final difference = now.difference(event.timestamp);
    
    String timeAgo;
    if (difference.inDays > 0) {
      timeAgo = '${difference.inDays} ${difference.inDays == 1 ? "dzień" : "dni"} temu';
    } else if (difference.inHours > 0) {
      timeAgo = '${difference.inHours} godzin temu';
    } else if (difference.inMinutes > 0) {
      timeAgo = '${difference.inMinutes} minut temu';
    } else {
      timeAgo = 'właśnie teraz';
    }

    return TimelineTile(
      isFirst: isFirst,
      isLast: isLast,
      beforeLineStyle: LineStyle(
        color: _getColorForAction(event.action).withOpacity(0.3),
        thickness: 2,
      ),
      indicatorStyle: IndicatorStyle(
        width: 40,
        height: 40,
        indicator: Container(
          decoration: BoxDecoration(
            color: _getColorForAction(event.action),
            shape: BoxShape.circle,
          ),
          child: Icon(
            _getIconForAction(event.action),
            color: Colors.white,
            size: 20,
          ),
        ),
      ),
      endChild: Container(
        margin: const EdgeInsets.only(left: 16, bottom: 24),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Action title
            Row(
              children: [
                Expanded(
                  child: Text(
                    event.actionText,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getColorForAction(event.action).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    timeAgo,
                    style: TextStyle(
                      fontSize: 12,
                      color: _getColorForAction(event.action),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            
            // Description
            Text(
              event.descriptionText,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade700,
              ),
            ),
            
            const SizedBox(height: 12),
            
            // Metadata
            Row(
              children: [
                Icon(Icons.person_outline, size: 14, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(
                  event.performedByName ?? 'System',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(width: 16),
                Icon(Icons.access_time, size: 14, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(
                  dateFormat.format(event.timestamp),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getColorForAction(CardHistoryAction action) {
    switch (action) {
      case CardHistoryAction.assigned:
        return Colors.green;
      case CardHistoryAction.unassigned:
        return Colors.orange;
      case CardHistoryAction.deleted:
        return Colors.red;
      case CardHistoryAction.updated:
        return Colors.blue;
    }
  }

  IconData _getIconForAction(CardHistoryAction action) {
    switch (action) {
      case CardHistoryAction.assigned:
        return Icons.add_card;
      case CardHistoryAction.unassigned:
        return Icons.credit_card_off;
      case CardHistoryAction.deleted:
        return Icons.delete;
      case CardHistoryAction.updated:
        return Icons.edit;
    }
  }
}
