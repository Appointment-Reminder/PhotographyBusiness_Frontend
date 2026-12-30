import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photography_business_frontend/core/presentation/theme/app_text_styles.dart';
import 'package:photography_business_frontend/features/commission/presentation/commission_providers.dart';
import 'package:photography_business_frontend/features/commission/presentation/widgets/commission_columns.dart';
import 'package:photography_business_frontend/features/appointment/presentation/providers/appointment_addon_providers.dart';
import 'package:photography_business_frontend/features/business/domain/entities/business_member.dart';
import 'package:photography_business_frontend/features/business/presentation/providers/member_providers.dart';
import 'package:photography_business_frontend/features/package/presentation/widgets/member/member_list_card.dart';

class TeamCommissionsView extends ConsumerStatefulWidget {
  final int businessId;
  const TeamCommissionsView({super.key, required this.businessId});

  @override
  ConsumerState<TeamCommissionsView> createState() => _TeamCommissionsViewState();
}

class _TeamCommissionsViewState extends ConsumerState<TeamCommissionsView> {
  String? _selectedId;
  String? _editingId;

  /// Packages | Add-ons side of the member panel. Held here, not per Member,
  /// so it survives selecting another Member.
  bool _showAddons = false;

  static const _inviteRoles = ['photographer', 'assistant', 'admin'];

  Future<void> _handleSaveRole(String memberId, String role) async {
    final member = ref.read(businessMembersProvider(widget.businessId)).members
        .firstWhere((m) => m.id.toString() == memberId);
    await ref.read(businessMemberFormNotifierProvider.notifier)
        .updateRole(widget.businessId, member.id, role, member.isActive);
    setState(() => _editingId = null);
  }

  List<MemberData> _toMemberData(List<BusinessMember> members) {
    return members.map((m) => MemberData(
      id: m.id.toString(),
      name: m.userName ?? 'Unknown',
      role: m.role,
      email: m.userEmail ?? '',
    )).toList();
  }

  Widget _sideSwitch() => SegmentedButton<bool>(
        showSelectedIcon: false,
        style: const ButtonStyle(visualDensity: VisualDensity.compact),
        segments: const [
          ButtonSegment(value: false, label: Text('Packages')),
          ButtonSegment(value: true, label: Text('Add-ons')),
        ],
        selected: {_showAddons},
        onSelectionChanged: (v) => setState(() => _showAddons = v.first),
      );

  Future<void> _handleInvite(String email, String role) =>
      ref.read(businessMemberFormNotifierProvider.notifier).invite(widget.businessId, email, role);

  @override
  Widget build(BuildContext context) {
    final memberState = ref.watch(businessMembersProvider(widget.businessId));

    if (memberState.isLoading && memberState.members.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    final error = memberState.error;
    if (error != null) return Center(child: Text(error));

    final members = _toMemberData(memberState.members);

    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('PHOTOGRAPHY STUDIO', style: AppTextStyles.monoMuted10.copyWith(letterSpacing: 2.8)),
          const SizedBox(height: 8),
          Text('Team & Commissions', style: AppTextStyles.heading24),
          const SizedBox(height: 32),
          Expanded(
            child: members.isEmpty ? _buildEmpty() : _buildContent(members),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    // No members yet — still render the card so "+ Invite" bootstraps the team.
    return MemberListCard(
      members: const [],
      selectedId: '',
      editingId: null,
      onSelect: (id) => setState(() => _selectedId = id),
      onEditTap: (id) => setState(() {
        print('Editing id tiped in team commission view');
        _editingId = id;
      }),
      onCancelEdit: () => setState(() => _editingId = null),
      onSave: _handleSaveRole,
      onInvite: _handleInvite,
      inviteRoles: _inviteRoles,
    );
  }

  Widget _buildContent(List<MemberData> members) {
    if (_selectedId == null || !members.any((m) => m.id == _selectedId)) {
      _selectedId = members.first.id;
    }
    final selected = members.firstWhere((m) => m.id == _selectedId);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MemberListCard(
          members: members,
          selectedId: _selectedId!,
          editingId: _editingId,
          onSelect: (id) => setState(() => _selectedId = id),
          onEditTap: (id) => setState(() {
            _editingId = id;
          }),
          onCancelEdit: () => setState(() => _editingId = null),
          onSave: _handleSaveRole,
          onInvite: _handleInvite,
          inviteRoles: _inviteRoles,
        ),
        const SizedBox(width: 20),
        Expanded(
          child: SizedBox(
            height: 480,
            child: CommissionColumns(
              provider: _showAddons
                  ? addonCommissionBoardProvider(widget.businessId)
                  : packageCommissionBoardProvider(widget.businessId),
              memberId: int.parse(selected.id),
              itemLabel: _showAddons ? 'Add-on' : 'Package',
              noneLabel: _showAddons ? '0 EUR' : 'none',
              header: _sideSwitch(),
              canManage: ref.watch(isBusinessManagerProvider(widget.businessId)),
            ),
          ),
        ),
      ],
    );
  }
}
