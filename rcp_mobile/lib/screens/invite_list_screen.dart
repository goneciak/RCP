import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/invite_provider.dart';
import '../models/invite.dart';
import '../l10n/app_localizations.dart';
import 'send_invite_screen.dart';

class InviteListScreen extends StatefulWidget {
  const InviteListScreen({super.key});

  @override
  State<InviteListScreen> createState() => _InviteListScreenState();
}

class _InviteListScreenState extends State<InviteListScreen> {
  String _filter = 'all'; // all, pending, expired

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInvites();
    });
  }

  Future<void> _loadInvites() async {
    final provider = Provider.of<InviteProvider>(context, listen: false);
    await provider.fetchInvites();
  }

  Future<void> _resendInvite(String inviteId) async {
    final l10n = AppLocalizations.of(context)!;
    final provider = Provider.of<InviteProvider>(context, listen: false);
    final success = await provider.resendInvite(inviteId);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.inviteSent),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? l10n.inviteError),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _deleteInvite(String inviteId, String email) async {
    final l10n = AppLocalizations.of(context)!;
    
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteInvite),
        content: Text('${l10n.delete} $email?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    if (!mounted) return;

    final provider = Provider.of<InviteProvider>(context, listen: false);
    final success = await provider.deleteInvite(inviteId);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.inviteDeleted),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? l10n.error),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  List<Invite> _getFilteredInvites(InviteProvider provider) {
    switch (_filter) {
      case 'pending':
        return provider.pendingInvites;
      case 'expired':
        return provider.expiredInvites;
      default:
        return provider.invites;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.invites),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            initialValue: _filter,
            onSelected: (value) {
              setState(() {
                _filter = value;
              });
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'all',
                child: Text(l10n.filter),
              ),
              PopupMenuItem(
                value: 'pending',
                child: Text(l10n.invitePending),
              ),
              PopupMenuItem(
                value: 'expired',
                child: Text(l10n.inviteExpired),
              ),
            ],
          ),
        ],
      ),
      body: Consumer<InviteProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.invites.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null && provider.invites.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline,
                      size: 64, color: Colors.red.shade300),
                  const SizedBox(height: 16),
                  Text(provider.error!),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _loadInvites,
                    icon: const Icon(Icons.refresh),
                    label: Text(l10n.tryAgain),
                  ),
                ],
              ),
            );
          }

          final invites = _getFilteredInvites(provider);

          if (invites.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.mail_outline,
                      size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text(
                    _filter == 'pending'
                        ? l10n.noInvites
                        : _filter == 'expired'
                            ? l10n.noInvites
                            : l10n.noInvites,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SendInviteScreen(),
                        ),
                      );
                      _loadInvites();
                    },
                    icon: const Icon(Icons.add),
                    label: Text(l10n.sendInvite),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _loadInvites,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: invites.length,
              itemBuilder: (context, index) {
                final invite = invites[index];
                return _InviteCard(
                  invite: invite,
                  onResend: () => _resendInvite(invite.id),
                  onDelete: () => _deleteInvite(invite.id, invite.email),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const SendInviteScreen(),
            ),
          );
          _loadInvites();
        },
        icon: const Icon(Icons.add),
        label: Text(l10n.sendInvite),
      ),
    );
  }
}

class _InviteCard extends StatelessWidget {
  final Invite invite;
  final VoidCallback onResend;
  final VoidCallback onDelete;

  const _InviteCard({
    required this.invite,
    required this.onResend,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('d MMM yyyy, HH:mm', 'pl_PL');
    final isExpired = invite.isExpired;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Email and status
            Row(
              children: [
                Icon(
                  Icons.email,
                  size: 20,
                  color: isExpired ? Colors.grey : Colors.blue,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    invite.email,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isExpired
                        ? Colors.red.shade100
                        : Colors.green.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    invite.statusText,
                    style: TextStyle(
                      fontSize: 12,
                      color: isExpired
                          ? Colors.red.shade900
                          : Colors.green.shade900,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Role
            Row(
              children: [
                const Icon(Icons.badge, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  'Rola: ${invite.roleDisplayName}',
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ],
            ),

            // Employee (if linked)
            if (invite.employeeId != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.person, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(
                    'Powiązany pracownik',
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 8),

            // Dates
            Text(
              'Wysłano: ${dateFormat.format(invite.createdAt)}',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            if (isExpired)
              Text(
                'Wygasło: ${dateFormat.format(invite.expiresAt)}',
                style: TextStyle(fontSize: 12, color: Colors.red.shade600),
              ),

            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),

            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (isExpired)
                  TextButton.icon(
                    onPressed: onResend,
                    icon: const Icon(Icons.send, size: 18),
                    label: const Text('Wyślij ponownie'),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.blue,
                    ),
                  ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete, size: 18),
                  label: const Text('Usuń'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
