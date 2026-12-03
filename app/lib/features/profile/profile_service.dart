import 'package:pocketbase/pocketbase.dart';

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
