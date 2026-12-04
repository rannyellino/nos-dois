import 'package:material_ui/material_ui.dart';
import 'package:pocketbase/pocketbase.dart';

import '../../core/errors.dart';
import '../auth/auth_widgets.dart';
import 'brazil_states.dart';
import 'profile_service.dart';

const _months = [
  'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho',
  'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro',
];

/// Etapa "Sobre você" logo depois do primeiro acesso: 2 passos obrigatórios (interesses e desde quando estão
/// juntos) e 3 opcionais, cada um com "Pular" e "Prefiro não dizer". Grava tudo de uma vez no fim.
class AboutYouScreen extends StatefulWidget {
  const AboutYouScreen({
    super.key,
    required this.service,
    required this.initialName,
    required this.onSignOut,
    this.initial,
    this.now,
  });

  /// Perfil salvo: com ele a tela abre em modo de edição (preenchida, "Salvar" no fim, "Cancelar" na barra) e
  /// fecha devolvendo true ao salvar.
  final RecordModel? initial;

  final ProfileService service;
  final String initialName;
  final VoidCallback onSignOut;

  /// Só para teste: "hoje" fixo para o seletor de mês.
  final DateTime? now;

  @override
  State<AboutYouScreen> createState() => _AboutYouScreenState();
}

class _AboutYouScreenState extends State<AboutYouScreen> {
  static const _total = 5;

  late final ProfileDraft _draft =
      widget.initial == null ? ProfileDraft() : ProfileDraft.fromRecord(widget.initial!);
  final _name = TextEditingController();
  final _city = TextEditingController();
  final _profession = TextEditingController();
  late Future<List<Interest>> _interests;
  int _step = 0;
  bool _saving = false;
  String? _error;

  DateTime get _now => widget.now ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    _name.text = _editing ? _draft.name : widget.initialName;
    _city.text = _draft.city;
    _profession.text = _draft.professionText;
    _interests = widget.service.interests();
  }

  @override
  void dispose() {
    _name.dispose();
    _city.dispose();
    _profession.dispose();
    super.dispose();
  }

  bool get _optional => _step >= 2;
  bool get _editing => widget.initial != null;

  /// Confere o passo atual; devolve a mensagem do que falta ou null.
  String? _validateStep() {
    switch (_step) {
      case 0:
        if (_name.text.trim().isEmpty) return 'Conte como podemos te chamar.';
        if (_draft.interestIds.isEmpty) return 'Escolha pelo menos um interesse.';
      case 1:
        if (_draft.togetherSince == null) return 'Escolha o mês e o ano.';
      case 3:
        if (_draft.location == Answer.answered && _draft.state == null && _city.text.trim().isNotEmpty) {
          return 'Escolha o estado da cidade.';
        }
    }
    return null;
  }

  void _syncTextFields() {
    _draft.name = _name.text;
    if (_draft.location != Answer.declined) {
      _draft.city = _city.text;
      _draft.location = _draft.state != null ? Answer.answered : Answer.unanswered;
    }
    if (_draft.profession != Answer.declined) {
      _draft.professionText = _profession.text;
      _draft.profession = _profession.text.trim().isNotEmpty ? Answer.answered : Answer.unanswered;
    }
  }

  void _next() {
    _syncTextFields();
    final error = _validateStep();
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    if (_step == _total - 1) {
      _save();
    } else {
      setState(() {
        _error = null;
        _step++;
      });
    }
  }

  /// "Pular" deixa a pergunta como não respondida (sem valor e sem "prefiro não dizer").
  void _skip() {
    switch (_step) {
      case 2:
        _draft.children = Answer.unanswered;
        _draft.hasChildren = null;
      case 3:
        _draft.location = Answer.unanswered;
        _draft.state = null;
        _city.clear();
      case 4:
        _draft.profession = Answer.unanswered;
        _profession.clear();
    }
    _next();
  }

  void _back() => setState(() {
        _error = null;
        _step--;
      });

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.service.save(_draft);
      // Cadastro: o app troca de tela sozinho quando a sessão recarrega. Edição: volta para o Perfil.
      if (_editing && mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = friendlyError(e);
        _step = _stepOfError(e) ?? _step;
      });
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Volta ao passo do campo que o servidor recusou.
  int? _stepOfError(Object e) {
    if (e is! ClientException) return null;
    final data = e.response['data'];
    if (data is! Map || data.isEmpty) return null;
    const steps = {
      'name': 0, 'interests': 0, 'together_since': 1, 'children': 2, 'state': 3, 'city': 3, 'profession': 4,
    };
    return steps[data.keys.first];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: _step > 0
            ? IconButton(tooltip: 'Voltar', icon: const Icon(Icons.arrow_back), onPressed: _saving ? null : _back)
            : null,
        automaticallyImplyLeading: false,
        title: Text('Passo ${_step + 1} de $_total', style: theme.textTheme.titleMedium),
        actions: [
          if (_editing)
            TextButton(onPressed: _saving ? null : () => Navigator.of(context).pop(false), child: const Text('Cancelar'))
          else if (_step == 0)
            TextButton(onPressed: widget.onSignOut, child: const Text('Sair')),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: Semantics(
            label: 'Progresso: passo ${_step + 1} de $_total',
            child: LinearProgressIndicator(value: (_step + 1) / _total),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: KeyedSubtree(key: ValueKey(_step), child: _stepBody(theme)),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FormMessage(_error),
                    const SizedBox(height: 16),
                    BusyButton(
                      label: _step == _total - 1 ? (_editing ? 'Salvar' : 'Concluir') : 'Continuar',
                      busy: _saving,
                      onPressed: _next,
                    ),
                    if (_optional)
                      TextButton(
                        onPressed: _saving ? null : _skip,
                        child: Text(_editing ? 'Limpar resposta' : 'Pular'),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepBody(ThemeData theme) => switch (_step) {
        0 => _interestsStep(theme),
        1 => _sinceStep(theme),
        2 => _childrenStep(theme),
        3 => _locationStep(theme),
        _ => _professionStep(theme),
      };

  Widget _header(ThemeData theme, String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text(title, style: theme.textTheme.headlineMedium)),
        const SizedBox(height: 8),
        Text(subtitle, style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _interestsStep(ThemeData theme) {
    final first = widget.initialName.trim().split(' ').first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(
          theme,
          first.isEmpty ? 'Oi!' : 'Oi, $first!',
          'Conta pra gente do que você gosta. As ideias do dia vão sair do que vocês dois curtem.',
        ),
        TextField(
          controller: _name,
          decoration: const InputDecoration(labelText: 'Como podemos te chamar'),
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: 24),
        FutureBuilder<List<Interest>>(
          future: _interests,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final list = snap.data ?? const <Interest>[];
            if (snap.hasError || list.isEmpty) {
              return Column(
                children: [
                  Text(
                    snap.hasError ? friendlyError(snap.error!) : 'Não encontramos os interesses agora.',
                    textAlign: TextAlign.center,
                  ),
                  TextButton(
                    onPressed: () => setState(() => _interests = widget.service.interests()),
                    child: const Text('Tentar de novo'),
                  ),
                ],
              );
            }
            return _interestChips(theme, list);
          },
        ),
      ],
    );
  }

  Widget _interestChips(ThemeData theme, List<Interest> list) {
    final byCategory = <String, List<Interest>>{};
    for (final i in list) {
      byCategory.putIfAbsent(i.category, () => []).add(i);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final entry in byCategory.entries) ...[
          Text(interestCategories[entry.key] ?? entry.key, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final i in entry.value)
                FilterChip(
                  key: ValueKey('interest-${i.id}'),
                  label: Text(i.name),
                  selected: _draft.interestIds.contains(i.id),
                  onSelected: (on) => setState(() {
                    on ? _draft.interestIds.add(i.id) : _draft.interestIds.remove(i.id);
                    _error = null;
                  }),
                ),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ],
    );
  }

  Widget _sinceStep(ThemeData theme) {
    final now = _now;
    final years = [for (var y = now.year; y >= 1950; y--) y];
    // Sem mês futuro: no ano atual, só até o mês de hoje.
    final lastMonth = _draft.year == now.year ? now.month : 12;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(theme, 'Desde quando vocês estão juntos?', 'Não precisa ser exato. O mês e o ano já bastam.'),
        DropdownButtonFormField<int>(
          key: const ValueKey('since-month'),
          isExpanded: true,
          initialValue: _draft.month,
          decoration: const InputDecoration(labelText: 'Mês'),
          items: [
            for (var m = 1; m <= lastMonth; m++) DropdownMenuItem(value: m, child: Text(_months[m - 1])),
          ],
          onChanged: (m) => setState(() {
            _draft.month = m;
            _error = null;
          }),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<int>(
          key: const ValueKey('since-year'),
          isExpanded: true,
          initialValue: _draft.year,
          decoration: const InputDecoration(labelText: 'Ano'),
          menuMaxHeight: 320,
          items: [for (final y in years) DropdownMenuItem(value: y, child: Text('$y'))],
          onChanged: (y) => setState(() {
            _draft.year = y;
            if (y == now.year && (_draft.month ?? 0) > now.month) _draft.month = null;
            _error = null;
          }),
        ),
      ],
    );
  }

  Widget _childrenStep(ThemeData theme) {
    String? selected;
    if (_draft.children == Answer.declined) {
      selected = 'declined';
    } else if (_draft.children == Answer.answered) {
      selected = _draft.hasChildren! ? 'yes' : 'no';
    }
    void choose(String value) => setState(() {
          _draft.children = value == 'declined' ? Answer.declined : Answer.answered;
          _draft.hasChildren = value == 'declined' ? null : value == 'yes';
        });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(theme, 'Vocês têm filhos?', 'Ajuda a sugerir programas que cabem na rotina de vocês.'),
        RadioGroup<String>(
          groupValue: selected,
          onChanged: (v) => choose(v!),
          child: const Column(
            children: [
              RadioListTile(value: 'yes', title: Text('Sim')),
              RadioListTile(value: 'no', title: Text('Não')),
              RadioListTile(value: 'declined', title: Text('Prefiro não dizer')),
            ],
          ),
        ),
      ],
    );
  }

  Widget _locationStep(ThemeData theme) {
    final declined = _draft.location == Answer.declined;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(theme, 'Onde vocês moram?', 'Para sugerir coisas que dá para fazer por perto.'),
        DropdownButtonFormField<String>(
          key: const ValueKey('state'),
          // Ocupa a largura do campo: nome longo de estado não estoura a tela.
          isExpanded: true,
          initialValue: _draft.state,
          decoration: const InputDecoration(labelText: 'Estado'),
          menuMaxHeight: 360,
          items: [
            for (final e in brazilStates.entries) DropdownMenuItem(value: e.key, child: Text('${e.value} (${e.key})')),
          ],
          onChanged: declined ? null : (v) => setState(() => _draft.state = v),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _city,
          enabled: !declined && _draft.state != null,
          maxLength: 80,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: 'Cidade',
            helperText: _draft.state == null && !declined ? 'Escolha o estado primeiro.' : null,
          ),
        ),
        CheckboxListTile(
          value: declined,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: const Text('Prefiro não dizer'),
          onChanged: (on) => setState(() {
            _draft.location = on! ? Answer.declined : Answer.unanswered;
            if (on) {
              _draft.state = null;
              _city.clear();
            }
          }),
        ),
      ],
    );
  }

  Widget _professionStep(ThemeData theme) {
    final declined = _draft.profession == Answer.declined;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(theme, 'O que você faz da vida?', 'Sua profissão ou o que ocupa seus dias. Fica só entre vocês dois.'),
        TextField(
          controller: _profession,
          enabled: !declined,
          maxLength: 80,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Profissão'),
        ),
        CheckboxListTile(
          value: declined,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: const Text('Prefiro não dizer'),
          onChanged: (on) => setState(() {
            _draft.profession = on! ? Answer.declined : Answer.unanswered;
            if (on) _profession.clear();
          }),
        ),
      ],
    );
  }
}
