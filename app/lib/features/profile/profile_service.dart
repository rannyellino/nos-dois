import 'package:pocketbase/pocketbase.dart';

import 'brazil_states.dart';

/// Situação de uma pergunta opcional: ainda não respondida, respondida ou "prefiro não dizer".
enum Answer { unanswered, answered, declined }

class Interest {
  const Interest({required this.id, required this.name, required this.category});

  final String id;
  final String name;
  final String category;
}

/// Respostas da etapa "Sobre você" enquanto a pessoa preenche. Só vira requisição em [ProfileService.buildBody].
class ProfileDraft {
  ProfileDraft();

  /// Rascunho já preenchido com o perfil salvo (para editar).
  factory ProfileDraft.fromRecord(RecordModel user) {
    final d = ProfileDraft()..name = user.getStringValue('name');
    d.interestIds.addAll(user.getListValue<String>('interests'));
    final since = user.getStringValue('together_since');
    if (since.length == 7) {
      d.year = int.tryParse(since.substring(0, 4));
      d.month = int.tryParse(since.substring(5));
    }
    final declined = user.getListValue<String>('declined');
    final children = user.getStringValue('children');
    if (declined.contains('children')) {
      d.children = Answer.declined;
    } else if (children.isNotEmpty) {
      d.children = Answer.answered;
      d.hasChildren = children == 'yes';
    }
    final state = user.getStringValue('state');
    if (declined.contains('location')) {
      d.location = Answer.declined;
    } else if (state.isNotEmpty) {
      d.location = Answer.answered;
      d.state = state;
      d.city = user.getStringValue('city');
    }
    final profession = user.getStringValue('profession');
    if (declined.contains('profession')) {
      d.profession = Answer.declined;
    } else if (profession.isNotEmpty) {
      d.profession = Answer.answered;
      d.professionText = profession;
    }
    return d;
  }

  String name = '';
  final Set<String> interestIds = {};
  int? year;
  int? month;

  Answer children = Answer.unanswered;
  bool? hasChildren;

  Answer location = Answer.unanswered;
  String? state;
  String city = '';

  Answer profession = Answer.unanswered;
  String professionText = '';

  /// "YYYY-MM" ou null se ainda falta ano ou mês.
  String? get togetherSince =>
      (year == null || month == null) ? null : '$year-${month!.toString().padLeft(2, '0')}';
}

const notInformed = 'Não informado';
const declinedText = 'Prefiro não dizer';
const _monthNames = [
  'janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho',
  'julho', 'agosto', 'setembro', 'outubro', 'novembro', 'dezembro',
];

/// "2019-03" -> "março de 2019"; vazio quando não há data.
String describeMonth(String yearMonth) {
  if (yearMonth.length != 7) return '';
  final month = int.tryParse(yearMonth.substring(5)) ?? 0;
  if (month < 1 || month > 12) return '';
  return '${_monthNames[month - 1]} de ${yearMonth.substring(0, 4)}';
}

/// Valor de uma pergunta opcional para mostrar: a resposta, "Prefiro não dizer" ou "Não informado" (nunca vazio).
/// [item] = children | location | profession.
String describeAnswer(RecordModel user, String item) {
  if (user.getListValue<String>('declined').contains(item)) return declinedText;
  switch (item) {
    case 'children':
      return switch (user.getStringValue('children')) { 'yes' => 'Sim', 'no' => 'Não', _ => notInformed };
    case 'location':
      final state = user.getStringValue('state');
      if (state.isEmpty) return notInformed;
      final city = user.getStringValue('city');
      final stateName = brazilStates[state] ?? state;
      return city.isEmpty ? stateName : '$city, $state';
    case 'profession':
      final p = user.getStringValue('profession');
      return p.isEmpty ? notInformed : p;
  }
  return notInformed;
}

/// O que a aba Perfil mostra, já em texto.
class ProfileSummary {
  const ProfileSummary({
    required this.name,
    required this.interests,
    required this.togetherSince,
    required this.children,
    required this.location,
    required this.profession,
    required this.partner,
    required this.coupleSince,
  });

  /// [members] = pessoas do casal (com a própria); [couple] nulo se ainda não há casal.
  factory ProfileSummary.from({
    required RecordModel user,
    required List<String> interestNames,
    RecordModel? couple,
    List<RecordModel> members = const [],
  }) {
    final partner = members.where((m) => m.id != user.id).toList();
    final coupleSince = describeMonth(couple?.getStringValue('together_since') ?? '');
    return ProfileSummary(
      name: user.getStringValue('name'),
      interests: interestNames,
      togetherSince: describeMonth(user.getStringValue('together_since')).ifEmpty(notInformed),
      children: describeAnswer(user, 'children'),
      location: describeAnswer(user, 'location'),
      profession: describeAnswer(user, 'profession'),
      partner: partner.isEmpty
          ? 'Esperando seu par entrar'
          : partner.first.getStringValue('name').trim().split(RegExp(r'\s+')).first,
      coupleSince: coupleSince.ifEmpty('Data não informada'),
    );
  }

  final String name;
  final List<String> interests;
  final String togetherSince;
  final String children;
  final String location;
  final String profession;
  final String partner;
  final String coupleSince;
}

extension on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}

/// Perfil "Sobre você" (users). Regras de validação de verdade estão no servidor (pb_hooks/profile.pb.js).
class ProfileService {
  ProfileService(this.pb);

  final PocketBase pb;

  /// Completo = pelo menos 1 interesse e o mês/ano em que começaram a ficar juntos.
  static bool isComplete(RecordModel user) =>
      user.getListValue<String>('interests').isNotEmpty && user.getStringValue('together_since').isNotEmpty;

  /// Corpo do PATCH. "Prefiro não dizer" grava o campo vazio e entra em `declined`; pular grava só o campo vazio.
  static Map<String, dynamic> buildBody(ProfileDraft d) {
    final declined = <String>[];
    final body = <String, dynamic>{
      'name': d.name.trim(),
      'interests': d.interestIds.toList(),
      'together_since': d.togetherSince ?? '',
      'children': '',
      'state': '',
      'city': '',
      'profession': '',
    };
    switch (d.children) {
      case Answer.answered when d.hasChildren != null:
        body['children'] = d.hasChildren! ? 'yes' : 'no';
      case Answer.declined:
        declined.add('children');
      default:
    }
    switch (d.location) {
      case Answer.answered when d.state != null:
        body['state'] = d.state;
        body['city'] = d.city.trim();
      case Answer.declined:
        declined.add('location');
      default:
    }
    switch (d.profession) {
      case Answer.answered when d.professionText.trim().isNotEmpty:
        body['profession'] = d.professionText.trim();
      case Answer.declined:
        declined.add('profession');
      default:
    }
    body['declined'] = declined;
    return body;
  }

  /// Perfil da sessão e o casal, com nomes dos interesses e do par (users.viewRule deixa ver o par).
  Future<ProfileSummary> loadSummary() async {
    final me = pb.authStore.record!;
    final user = await pb.collection('users').getOne(me.id, expand: 'interests');
    final coupleId = user.getStringValue('couple');
    final couple = coupleId.isEmpty ? null : await pb.collection('couples').getOne(coupleId, expand: 'members');
    return ProfileSummary.from(
      user: user,
      interestNames: [for (final i in user.get<List<RecordModel>>('expand.interests')) i.getStringValue('name')],
      couple: couple,
      members: couple?.get<List<RecordModel>>('expand.members') ?? const [],
    );
  }

  Future<List<Interest>> interests() async {
    final records = await pb.collection('interests').getFullList(sort: 'category,name');
    return [
      for (final r in records)
        Interest(id: r.id, name: r.getStringValue('name'), category: r.getStringValue('category')),
    ];
  }

  /// Grava o perfil e recarrega a sessão: o app decide a próxima tela pelo usuário da sessão.
  Future<void> save(ProfileDraft draft) async {
    final id = pb.authStore.record!.id;
    await pb.collection('users').update(id, body: buildBody(draft));
    await pb.collection('users').authRefresh();
  }
}
