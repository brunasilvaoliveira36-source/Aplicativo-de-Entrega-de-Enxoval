import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../models/entrega_model.dart';
import '../models/carrinho_enxovais_model.dart';


// FUNÇÕES:
// 1. Registrar entregas normais.
// 2. Registrar entregas extras.
// 3. Registrar kits especiais.
// 4. Selecionar enxovais e tamanhos.
// 5. Registrar quantidades.
// 6. Enviar os itens em lote ao Supabase.

// CORREÇÕES:
// - Inicialização da camareira recebida pelo login.
// - Validação correta da camareira.
// - Correção da validação dos Dropdowns.
// - Proteção contra envio duplicado.
// - Limpeza somente após sucesso.

const Color verdeUnimed = Color(0xFF00995D);

class TelaEntrega extends StatefulWidget {
  final String? nomeCamareira;
  final VoidCallback? onEntregaSalva;

  const TelaEntrega({super.key, this.nomeCamareira, this.onEntregaSalva});

  @override
  State<TelaEntrega> createState() => _TelaEntregaState();
}

class _TelaEntregaState extends State<TelaEntrega> {
  // ========================================================
  // FORMULÁRIO
  // ========================================================

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _cargoController = TextEditingController(
    text: 'Camareira',
  );

  final TextEditingController _quantidadeController = TextEditingController();

  final TextEditingController _observacaoController = TextEditingController();

  // ========================================================
  // IDENTIFICAÇÃO
  // ========================================================

  String? _camareiraSelecionada;
  String? _periodoSelecionado;

  String? _tipoSelecionado;
  String? _kitEspecialSelecionado;

  String? _andarSelecionado;
  String? _leitoSelecionado;

  bool _salvando = false;
  bool _confirmacaoKit = false;

  // ========================================================
  // INICIALIZAÇÃO
  // ========================================================

  @override
  void initState() {
    super.initState();

    // Recebe o nome da camareira enviado pelo login.
    _camareiraSelecionada = widget.nomeCamareira?.trim();

    // Inicializa o período automaticamente.
    _periodoSelecionado = _identificarPeriodo();
  }

  // ========================================================
  // CAMAREIRA FINAL
  // ========================================================
  //
  // Prioridade:
  // 1. Camareira recebida pelo login.
  // 2. Camareira selecionada manualmente.
  // ========================================================

  String get _camareiraFinal {
    final nomeLogin = widget.nomeCamareira?.trim() ?? '';

    if (nomeLogin.isNotEmpty) {
      return nomeLogin;
    }

    return _camareiraSelecionada?.trim() ?? '';
  }

  // ========================================================
  // ITENS TEMPORÁRIOS
  // ========================================================

  final List<ItemCarrinhoEnxoval> _itensEntrega = [];

  // ========================================================
  // CAMAREIRAS
  // ========================================================

  final List<String> _camareiras = [
    'Aline Ferreira',
    'Ana Paula',
    'Azenir Sanches',
    'Cristiane Centurion',
    'Lourdes Rezende',
    'Sandra Ojeda',
    'Vera Lucia',
    'Renata Maidana',
  ];

  // ========================================================
  // OPÇÕES
  // ========================================================

  final List<String> _tiposEntrega = ['Enxoval Normal', 'Extra'];

  final List<String> _andares = ['1', '2', '3', '4', '5', '6', '7'];

  final List<String> _kitsEspeciais = ['Acamado', 'Forrado', 'Kit Cardíaco'];

  // ========================================================
  // ENXOVAIS NORMAIS
  // ========================================================

  final List<String> _enxovais = [
    'Lençol Liso',
    'Toalha Adulto',
    'Fronha de posicionador',
    'Fronha',
    'Traçado',
    'Impermeável',
    'Camisola',
    'Pijama',
    'Short',
    'Kit Higiene',
    'Sabonete',
    'Manta',
    'Lençol Ped',
    'Manta Ped',
    'Cueiro',
    'Faixa de contenção',
    'Salete',
    'Travesseiro',
  ];

  // ========================================================
  // TAMANHOS
  // ========================================================

  final List<String> _tamanhosPijama = [
    'P',
    'M',
    'G',
    'GG',
    'EXG',
    'XGG',
    'XXGG',
    'EXGG',
    '3G',
    '4G',
    'ESPECIAL',
    'ÚNICO',
    '2 ANOS',
    '4 ANOS',
    '6 ANOS',
    '8 ANOS',
    '10 ANOS',
    '12 ANOS',
    '14 ANOS',
  ];

  final List<String> _tamanhosAdulto = [
    'P',
    'M',
    'G',
    'GG',
    'EXG',
    'XGG',
    'XXGG',
    'EXGG',
    '3G',
    '4G',
    'ESPECIAL',
    'ÚNICO',
    '2 ANOS',
    '4 ANOS',
    '6 ANOS',
    '8 ANOS',
    '10 ANOS',
    '12 ANOS',
    '14 ANOS',
  ];

  // ========================================================
  // KITS ESPECIAIS
  // ========================================================

  final List<String> _enxovaisAcamado = [
    'Lençol Liso',
    'Fronha de posicionador',
    'Fronha',
    'Impermeável',
    'Traçado',
    'Manta',
    'Toalha Adulto',
    'Kit Higiene',
    'Camisola',
    'Pijama',
    'Short',
  ];

  final List<String> _enxovaisForrado = ['Lençol Liso', 'Fronha de posicionador'];

  final List<String> _enxovaisCardiaco = [
    'Lençol Liso',
    'Fronha de posicionador',
    'Fronha',
    'Toalha Adulto',
    'Manta',
    'Kit Higiene',
    'Traçado',
    'Impermeável',
    'Camisola',
  ];

  // ========================================================
  // QUANTIDADES DOS KITS SEM TAMANHO
  // ========================================================

  final Map<String, int> _quantidadesKit = {
    'Lençol Liso': 0,
    'Fronha de posicionador': 0,
    'Fronha': 0,
    'Impermeável': 0,
    'Traçado': 0,
    'Manta': 0,
    'Toalha Adulto': 0,
    'Kit Higiene': 0,
    'Camisola': 0,
    'Pijama': 0,
    'Short': 0,
  };

  // ========================================================
  // QUANTIDADES DOS KITS COM TAMANHO
  // ========================================================

  final Map<String, Set<String>> _tamanhosKit = {};

  final Map<String, Map<String, int>> _quantidadesPorTamanhoKit = {};

  // ========================================================
  // QUANTIDADES DA ENTREGA NORMAL
  // ========================================================

  final Map<String, bool> _enxovaisSelecionados = {};

  final Map<String, int> _quantidadesEnxoval = {};

  final Map<String, Set<String>> _tamanhosPorEnxoval = {};

  final Map<String, Map<String, int>> _quantidadesPorTamanho = {};

  // ========================================================
  // LEITOS POR ANDAR
  // ========================================================

  static final Map<String, List<String>> _leitosPorAndar = {

    '1': [
      // Leitos especiais do 3º andar
      'SATÉLITE',
      '1',
      '2',
      '3',
      '4',
      '5',
      '6',
      '7',
      '8',
      '9',
      '10'  
    ],

    '2': ['UTI 01', 'UTI 02', 'UCO', 'SATÉLITE'],

    '3': [
      // Leitos especiais do 3º andar
      'UTI MISTA',
      'SATÉLITE UTI MISTA',
      'SATÉLITE 3 ANDAR',
      'LACTÁRIO',


      // Quartos convencionais
      '301',
      '302',

      ...List.generate(36, (index) {
        final quarto = (index ~/ 2) + 3;
        final leito = (index % 2) + 1;

        return '3${quarto.toString().padLeft(2, '0')} - $leito';
      }),
    ],

    '5': [
      '501',
      '502',
      ...List.generate(36, (index) {
        final quarto = (index ~/ 2) + 3;
        final leito = (index % 2) + 1;

        return '5${quarto.toString().padLeft(2, '0')} - $leito';
      }),
    ],

    '4': [
      '401',
      '402',
      ...List.generate(36, (index) {
        final quarto = (index ~/ 2) + 3;
        final leito = (index % 2) + 1;

        return '4${quarto.toString().padLeft(2, '0')} - $leito';
      }),
    ],

    '6': [
      '601',
      '602',
      ...List.generate(36, (index) {
        final quarto = (index ~/ 2) + 3;
        final leito = (index % 2) + 1;

        return '6${quarto.toString().padLeft(2, '0')} - $leito';
      }),
    ],

    '7': [
      '701',
      '702',
      ...List.generate(36, (index) {
        final quarto = (index ~/ 2) + 3;
        final leito = (index % 2) + 1;

        return '7${quarto.toString().padLeft(2, '0')} - $leito';
      }),
    ],
  };

  // ========================================================
  // LEITOS DISPONÍVEIS
  // ========================================================

  List<String> get _leitosDisponiveis {
    if (_andarSelecionado == null) {
      return [];
    }

    return _leitosPorAndar[_andarSelecionado] ?? [];
  }

  // ========================================================
  // IDENTIFICAR PERÍODO
  // ========================================================

  String _identificarPeriodo() {
    final hora = DateTime.now().hour;

    if (hora >= 4 && hora < 12) {
      return 'Manhã';
    }

    if (hora >= 12 && hora < 19) {
      return 'Tarde';
    }

    return 'Noite';
  }

  // ========================================================
  // VERIFICAR TAMANHOS
  // ========================================================

  bool _enxovalTemTamanho(String enxoval) {
    return ['Camisola', 'Pijama', 'Short'].contains(enxoval);
  }

  bool _enxovalKitTemTamanho(String enxoval) {
    return ['Camisola', 'Pijama', 'Short'].contains(enxoval);
  }

  // ========================================================
  // OBTER TAMANHOS
  // ========================================================

  List<String> _obterTamanhos(String enxoval) {
    if (enxoval == 'Pijama') {
      return _tamanhosPijama;
    }

    if (enxoval == 'Camisola' || enxoval == 'Short') {
      return _tamanhosAdulto;
    }

    return [];
  }

  // ========================================================
  // OBTER ENXOVAIS DO KIT
  // ========================================================

  List<String> _obterEnxovaisKit() {
    switch (_kitEspecialSelecionado) {
      case 'Acamado':
        return _enxovaisAcamado;

      case 'Forrado':
        return _enxovaisForrado;

      case 'Kit Cardíaco':
        return _enxovaisCardiaco;

      default:
        return [];
    }
  }

  // ========================================================
  // TOTAL DE PEÇAS DO KIT
  // ========================================================

  int get _totalPecasKit {
    int total = 0;

    for (final enxoval in _obterEnxovaisKit()) {
      if (_enxovalKitTemTamanho(enxoval)) {
        final quantidades =
            _quantidadesPorTamanhoKit[enxoval] ?? <String, int>{};

        total += quantidades.values.fold(
          0,
          (soma, quantidade) => soma + quantidade,
        );
      } else {
        total += _quantidadesKit[enxoval] ?? 0;
      }
    }

    return total;
  }

  // ========================================================
  // ALTERAR QUANTIDADE NORMAL
  // ========================================================

  void _alterarQuantidadeEnxoval(String enxoval, int alteracao) {
    setState(() {
      final atual = _quantidadesEnxoval[enxoval] ?? 0;
      final novaQuantidade = atual + alteracao;

      if (novaQuantidade >= 0) {
        _quantidadesEnxoval[enxoval] = novaQuantidade;
      }
    });
  }

  // ========================================================
  // ALTERAR QUANTIDADE KIT
  // ========================================================

  void _alterarQuantidadeKit(String enxoval, int alteracao) {
    setState(() {
      final atual = _quantidadesKit[enxoval] ?? 0;
      final novaQuantidade = atual + alteracao;

      if (novaQuantidade >= 0) {
        _quantidadesKit[enxoval] = novaQuantidade;
      }
    });
  }

  // ========================================================
  // PREPARAR ITENS PARA SALVAR
  // ========================================================

  bool _prepararItensEntrega() {
    _itensEntrega.clear();

    // --------------------------------------------------------
    // KIT ESPECIAL
    // --------------------------------------------------------

    if (_kitEspecialSelecionado != null) {
      for (final enxoval in _obterEnxovaisKit()) {
        if (_enxovalKitTemTamanho(enxoval)) {
          final tamanhos = _tamanhosKit[enxoval] ?? <String>{};

          for (final tamanho in tamanhos) {
            final quantidade =
                _quantidadesPorTamanhoKit[enxoval]?[tamanho] ?? 0;

            if (quantidade <= 0) {
              continue;
            }

            _itensEntrega.add(
              ItemCarrinhoEnxoval(
                nome: enxoval,
                tamanho: tamanho,
                quantidade: quantidade,
              ),
            );
          }
        } else {
          final quantidade = _quantidadesKit[enxoval] ?? 0;

          if (quantidade <= 0) {
            continue;
          }

          _itensEntrega.add(
            ItemCarrinhoEnxoval(nome: enxoval, quantidade: quantidade),
          );
        }
      }

      return true;
    }

    // --------------------------------------------------------
    // ENTREGA NORMAL
    // --------------------------------------------------------

    for (final enxoval in _enxovais) {
      final selecionado = _enxovaisSelecionados[enxoval] ?? false;

      if (!selecionado) {
        continue;
      }

      // Enxovais com tamanho.
      if (_enxovalTemTamanho(enxoval)) {
        final tamanhos = _tamanhosPorEnxoval[enxoval] ?? <String>{};

        if (tamanhos.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Selecione um tamanho para $enxoval.'),
              backgroundColor: Colors.orange,
            ),
          );

          return false;
        }

        for (final tamanho in tamanhos) {
          final quantidade = _quantidadesPorTamanho[enxoval]?[tamanho] ?? 0;

          if (quantidade <= 0) {
            continue;
          }

          _itensEntrega.add(
            ItemCarrinhoEnxoval(
              nome: enxoval,
              tamanho: tamanho,
              quantidade: quantidade,
            ),
          );
        }
      }
      // Enxovais sem tamanho.
      else {
        final quantidade = _quantidadesEnxoval[enxoval] ?? 0;

        if (quantidade <= 0) {
          continue;
        }

        _itensEntrega.add(
          ItemCarrinhoEnxoval(nome: enxoval, quantidade: quantidade),
        );
      }
    }

    return true;
  }

  // ========================================================
  // ENVIAR KIT
  // ========================================================

  Future<void> _enviarKit() async {
    if (_salvando) {
      return;
    }

    if (!_prepararItensEntrega()) {
      if (mounted) {
        setState(() {
          _confirmacaoKit = false;
        });
      }

      return;
    }

    if (_itensEntrega.isEmpty) {
      setState(() {
        _confirmacaoKit = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Adicione a quantidade de pelo menos um enxoval.'),
          backgroundColor: Colors.orange,
        ),
      );

      return;
    }

    await _salvarEntrega();
  }

  // ========================================================
  // VALIDAR CAMPOS
  // ========================================================

  bool _validarCamposObrigatorios() {
    // Camareira.
    if (_camareiraFinal.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Identifique a camareira antes de continuar.'),
          backgroundColor: Colors.red,
        ),
      );

      return false;
    }

    // Tipo de entrega.
    if (_tipoSelecionado == null || _tipoSelecionado!.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecione o tipo de entrega.'),
          backgroundColor: Colors.red,
        ),
      );

      return false;
    }

    // Andar.
    if (_andarSelecionado == null || _andarSelecionado!.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecione o andar.'),
          backgroundColor: Colors.red,
        ),
      );

      return false;
    }

    // Leito.
    if (_leitoSelecionado == null || _leitoSelecionado!.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecione o leito.'),
          backgroundColor: Colors.red,
        ),
      );

      return false;
    }

    return true;
  }

  // ========================================================
  // SALVAR ENTREGA
  // ========================================================

  Future<void> _salvarEntrega() async {
    if (_salvando) {
      return;
    }

    // Preparar os itens.
    if (!_prepararItensEntrega()) {
      return;
    }

    // Atualizar período.
    final periodoAtual = _identificarPeriodo();

    setState(() {
      _periodoSelecionado = periodoAtual;
    });

    // ------------------------------------------------------
    // VALIDAR ESTADO DOS CAMPOS
    // ------------------------------------------------------

    if (!_validarCamposObrigatorios()) {
      return;
    }

    // ------------------------------------------------------
    // VALIDAR FORMULÁRIO
    // ------------------------------------------------------

    if (!_formKey.currentState!.validate()) {
      return;
    }

    // ------------------------------------------------------
    // VALIDAR ITENS
    // ------------------------------------------------------

    if (_itensEntrega.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Adicione pelo menos um item na entrega.'),
          backgroundColor: Colors.orange,
        ),
      );

      return;
    }

    // ------------------------------------------------------
    // INICIAR ENVIO
    // ------------------------------------------------------

    setState(() {
      _salvando = true;
    });

    try {
      // ------------------------------------------------------
      // ID ÚNICO DA ENTREGA
      // ------------------------------------------------------

      final entregaId = const Uuid().v4();

      final agora = DateTime.now();

      final dataEntrega = agora.toUtc();

      final horarioEntrega =
          '${agora.hour.toString().padLeft(2, '0')}:'
          '${agora.minute.toString().padLeft(2, '0')}';

      final dataEntregaFormatada =
          '${agora.year}-'
          '${agora.month.toString().padLeft(2, '0')}-'
          '${agora.day.toString().padLeft(2, '0')}';

      // ------------------------------------------------------
      // CRIAR REGISTROS
      // ------------------------------------------------------

      final entregas = _itensEntrega.map((item) {
        return EntregaModel(
          entregaId: entregaId,
          dataHora: dataEntrega,

          // CORREÇÃO:
          // Usa a camareira final, não uma variável vazia.
          colaborador: _camareiraFinal,

          cargo: _cargoController.text.trim(),
          periodo: periodoAtual,
          tipoEntrega: _tipoSelecionado!,
          andar: _andarSelecionado!,
          leito: _leitoSelecionado!,
          enxoval: item.nome,
          tamanho: item.tamanho ?? '',
          quantidade: item.quantidade,
          observacao: _observacaoController.text.trim(),
        );
      }).toList();

      // ------------------------------------------------------
      // PREPARAR DADOS PARA O SUPABASE
      // ------------------------------------------------------

      final dadosSupabase = entregas.map((entrega) {
        return {
          'data_entrega': dataEntregaFormatada,
          'horario': horarioEntrega,
          'entrega_id': entrega.entregaId,
          'camareira': entrega.colaborador,
          'cargo': entrega.cargo,
          'periodo': entrega.periodo,
          'tipo_entrega': entrega.tipoEntrega,
          'andar': entrega.andar,
          'leito': entrega.leito,
          'enxoval': entrega.enxoval,
          'tamanho': entrega.tamanho,
          'quantidade': entrega.quantidade,
          'observacao': entrega.observacao,
          'data_hora': entrega.dataHora.toIso8601String(),
        };
      }).toList();

      // ------------------------------------------------------
      // ENVIAR EM LOTE AO SUPABASE
      // ------------------------------------------------------

      await Supabase.instance.client.from('entregas').insert(dadosSupabase);

      if (!mounted) {
        return;
      }

      // Atualizar tela anterior.
      widget.onEntregaSalva?.call();

      // ------------------------------------------------------
      // MENSAGEM DE SUCESSO
      // ------------------------------------------------------

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${entregas.length} '
            '${entregas.length == 1 ? 'item registrado' : 'itens registrados'} '
            'com sucesso!',
          ),
          backgroundColor: verdeUnimed,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );

      // ------------------------------------------------------
      // LIMPAR FORMULÁRIO
      // ------------------------------------------------------

      _limparFormulario();
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Não foi possível registrar a entrega.\n'
            'Verifique a conexão e tente novamente.\n\n'
            'Erro: $e',
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 7),
        ),
      );

      debugPrint('ERRO AO ENVIAR ENTREGA PARA O SUPABASE: $e');
    } finally {
      if (mounted) {
        setState(() {
          _salvando = false;
        });
      }
    }
  }

  // ========================================================
  // LIMPAR FORMULÁRIO
  // ========================================================

  void _limparFormulario() {
    _quantidadesPorTamanhoKit.clear();

    _quantidadeController.clear();
    _observacaoController.clear();

    _enxovaisSelecionados.clear();
    _quantidadesEnxoval.clear();

    _tamanhosPorEnxoval.clear();
    _quantidadesPorTamanho.clear();

    _tamanhosKit.clear();
    _itensEntrega.clear();

    _quantidadesKit.updateAll((chave, quantidade) => 0);

    _cargoController.text = 'Camareira';

    setState(() {
      _confirmacaoKit = false;

      // Mantém a camareira que veio do login.
      _camareiraSelecionada = widget.nomeCamareira?.trim();

      _periodoSelecionado = _identificarPeriodo();

      _tipoSelecionado = null;
      _kitEspecialSelecionado = null;

      _andarSelecionado = null;
      _leitoSelecionado = null;
    });
  }

  // ========================================================
  // CAMPO DE TEXTO
  // ========================================================

  Widget _campoTexto({
    required String titulo,
    required String dica,
    required IconData icone,
    required TextEditingController controller,
    TextInputType teclado = TextInputType.text,
    bool obrigatorio = true,
    int maxLinhas = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: teclado,
      maxLines: maxLinhas,
      decoration: InputDecoration(
        labelText: titulo,
        hintText: dica,
        prefixIcon: Icon(icone, color: verdeUnimed),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
        labelStyle: const TextStyle(color: Color(0xFF68776E), fontSize: 13),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFFDCE5DF)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: verdeUnimed, width: 1.7),
        ),
      ),
      validator: (valor) {
        if (obrigatorio && (valor == null || valor.trim().isEmpty)) {
          return 'Preencha este campo.';
        }

        if (titulo == 'Quantidade' &&
            valor != null &&
            valor.trim().isNotEmpty) {
          final numero = int.tryParse(valor.trim());

          if (numero == null || numero <= 0) {
            return 'Informe uma quantidade maior que zero.';
          }
        }

        return null;
      },
    );
  }

  // ========================================================
  // CAMPO DE SELEÇÃO
  // ========================================================
  //
  // CORREÇÃO:
  // A chave do Dropdown muda quando o valor muda.
  // Isso força o Flutter a atualizar o estado interno.
  // ========================================================

  Widget _campoSelecao({
    required String titulo,
    required String dica,
    required IconData icone,
    required List<String> opcoes,
    required String? valor,
    required ValueChanged<String?> aoAlterar,
  }) {
    return DropdownButtonFormField<String>(
      key: ValueKey('$titulo-${valor ?? 'sem-selecao'}'),

      initialValue: valor,

      isExpanded: true,

      decoration: InputDecoration(
        labelText: titulo,
        hintText: dica,
        prefixIcon: Icon(icone, color: verdeUnimed),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
        labelStyle: const TextStyle(color: Color(0xFF68776E), fontSize: 13),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFFDCE5DF)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: verdeUnimed, width: 1.7),
        ),
      ),

      items: opcoes.map((opcao) {
        return DropdownMenuItem<String>(value: opcao, child: Text(opcao));
      }).toList(),

      onChanged: aoAlterar,

      validator: (valorFormulario) {
        // A validação utiliza o estado atual da tela.
        if (valor == null || valor.trim().isEmpty) {
          return 'Selecione uma opção.';
        }

        return null;
      },
    );
  }

  // ========================================================
  // TÍTULO DE SEÇÃO
  // ========================================================

  Widget _tituloSecao(String titulo) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 15),
      child: Row(
        children: [
          Container(
            width: 5,
            height: 25,
            decoration: BoxDecoration(
              color: verdeUnimed,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              titulo,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Color(0xFF26332C),
                letterSpacing: 0.1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ========================================================
  // CARD DE ENXOVAL NORMAL
  // ========================================================

  Widget _cardNovoEnxoval(String enxoval) {
    final selecionado = _enxovaisSelecionados[enxoval] ?? false;

    final quantidade = _quantidadesEnxoval[enxoval] ?? 0;

    final exigeTamanho = _enxovalTemTamanho(enxoval);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      color: Colors.white,
      shadowColor: const Color(0x14000000),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFE5EDE8)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Transform.scale(
                  scale: 1.2,
                  child: Checkbox(
                    value: selecionado,
                    activeColor: verdeUnimed,
                    onChanged: (valor) {
                      setState(() {
                        _enxovaisSelecionados[enxoval] = valor ?? false;

                        if (valor == false) {
                          _quantidadesEnxoval[enxoval] = 0;

                          _tamanhosPorEnxoval.remove(enxoval);

                          _quantidadesPorTamanho.remove(enxoval);
                        }
                      });
                    },
                  ),
                ),
                Expanded(
                  child: Text(
                    enxoval,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF26332C),
                    ),
                  ),
                ),
              ],
            ),

            // --------------------------------------------------
            // ENXOVAIS COM TAMANHO
            // --------------------------------------------------
            if (selecionado && exigeTamanho) ...[
              const SizedBox(height: 10),

              const Text(
                'Selecione um ou mais tamanhos',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _obterTamanhos(enxoval).map((tamanho) {
                  final tamanhoSelecionado =
                      _tamanhosPorEnxoval[enxoval]?.contains(tamanho) ?? false;

                  return FilterChip(
                    label: Text(
                      tamanho,
                      style: TextStyle(
                        color: tamanhoSelecionado ? Colors.white : Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    selected: tamanhoSelecionado,
                    selectedColor: verdeUnimed,
                    onSelected: (valor) {
                      setState(() {
                        _tamanhosPorEnxoval.putIfAbsent(
                          enxoval,
                          () => <String>{},
                        );

                        if (valor) {
                          _tamanhosPorEnxoval[enxoval]!.add(tamanho);
                        } else {
                          _tamanhosPorEnxoval[enxoval]!.remove(tamanho);

                          _quantidadesPorTamanho[enxoval]?.remove(tamanho);
                        }
                      });
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: 15),

              const Text(
                'Quantidades por tamanho',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: verdeUnimed,
                ),
              ),

              const SizedBox(height: 8),

              if ((_tamanhosPorEnxoval[enxoval]?.isNotEmpty ?? false))
                Column(
                  children: _tamanhosPorEnxoval[enxoval]!.map((tamanho) {
                    final quantidadeTamanho =
                        _quantidadesPorTamanho[enxoval]?[tamanho] ?? 0;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5EE),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              tamanho,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          IconButton(
                            onPressed: () {
                              setState(() {
                                final atual =
                                    _quantidadesPorTamanho[enxoval]?[tamanho] ??
                                    0;

                                if (atual > 0) {
                                  _quantidadesPorTamanho[enxoval]![tamanho] =
                                      atual - 1;
                                }
                              });
                            },
                            icon: const Icon(
                              Icons.remove_circle_outline,
                              color: Colors.red,
                            ),
                          ),

                          Text(
                            '$quantidadeTamanho',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          IconButton(
                            onPressed: () {
                              setState(() {
                                _quantidadesPorTamanho.putIfAbsent(
                                  enxoval,
                                  () => <String, int>{},
                                );

                                final atual =
                                    _quantidadesPorTamanho[enxoval]?[tamanho] ??
                                    0;

                                _quantidadesPorTamanho[enxoval]![tamanho] =
                                    atual + 1;
                              });
                            },
                            icon: const Icon(
                              Icons.add_circle_outline,
                              color: verdeUnimed,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
            ],

            // --------------------------------------------------
            // ENXOVAIS SEM TAMANHO
            // --------------------------------------------------
            if (selecionado && !exigeTamanho) ...[
              const SizedBox(height: 18),

              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Quantidade',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),

                  IconButton(
                    onPressed: quantidade > 0
                        ? () => _alterarQuantidadeEnxoval(enxoval, -1)
                        : null,
                    icon: const Icon(
                      Icons.remove_circle_outline,
                      color: Colors.red,
                    ),
                  ),

                  Container(
                    width: 45,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5EE),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$quantidade',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: verdeUnimed,
                      ),
                    ),
                  ),

                  IconButton(
                    onPressed: () => _alterarQuantidadeEnxoval(enxoval, 1),
                    icon: const Icon(
                      Icons.add_circle_outline,
                      color: verdeUnimed,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ========================================================
  // CARD DE KIT
  // ========================================================

  Widget _cardKit(String enxoval) {
    final quantidade = _quantidadesKit[enxoval] ?? 0;

    final exigeTamanho = _enxovalKitTemTamanho(enxoval);

    return Card(
      elevation: 1,
      color: Colors.white,
      shadowColor: const Color(0x12000000),
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE5EDE8)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    enxoval,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                if (!exigeTamanho) ...[
                  IconButton(
                    onPressed: quantidade > 0
                        ? () => _alterarQuantidadeKit(enxoval, -1)
                        : null,
                    icon: const Icon(Icons.remove_circle, color: Colors.red),
                  ),

                  Container(
                    width: 42,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5EE),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$quantidade',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: verdeUnimed,
                      ),
                    ),
                  ),

                  IconButton(
                    onPressed: () => _alterarQuantidadeKit(enxoval, 1),
                    icon: const Icon(Icons.add_circle, color: verdeUnimed),
                  ),
                ],
              ],
            ),

            // --------------------------------------------------
            // KIT COM TAMANHO
            // --------------------------------------------------
            if (exigeTamanho) ...[
              const SizedBox(height: 10),

              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _obterTamanhos(enxoval).map((tamanho) {
                  final selecionado =
                      _tamanhosKit[enxoval]?.contains(tamanho) ?? false;

                  return ChoiceChip(
                    label: Text(tamanho),
                    selected: selecionado,
                    selectedColor: verdeUnimed,
                    labelStyle: TextStyle(
                      color: selecionado ? Colors.white : Colors.black,
                    ),
                    onSelected: (_) {
                      setState(() {
                        _tamanhosKit.putIfAbsent(enxoval, () => <String>{});

                        if (_tamanhosKit[enxoval]!.contains(tamanho)) {
                          _tamanhosKit[enxoval]!.remove(tamanho);

                          _quantidadesPorTamanhoKit[enxoval]?.remove(tamanho);
                        } else {
                          _tamanhosKit[enxoval]!.add(tamanho);
                        }
                      });
                    },
                  );
                }).toList(),
              ),

              // --------------------------------------------------
              // QUANTIDADES POR TAMANHO
              // --------------------------------------------------
              if ((_tamanhosKit[enxoval]?.isNotEmpty ?? false))
                Column(
                  children: _tamanhosKit[enxoval]!.map((tamanho) {
                    final quantidadeTamanho =
                        _quantidadesPorTamanhoKit[enxoval]?[tamanho] ?? 0;

                    return Container(
                      margin: const EdgeInsets.only(top: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              tamanho,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          IconButton(
                            onPressed: () {
                              setState(() {
                                _quantidadesPorTamanhoKit.putIfAbsent(
                                  enxoval,
                                  () => <String, int>{},
                                );

                                final atual =
                                    _quantidadesPorTamanhoKit[enxoval]?[tamanho] ??
                                    0;

                                if (atual > 0) {
                                  _quantidadesPorTamanhoKit[enxoval]![tamanho] =
                                      atual - 1;
                                }
                              });
                            },
                            icon: const Icon(
                              Icons.remove_circle_outline,
                              color: Colors.red,
                            ),
                          ),

                          Text(
                            '$quantidadeTamanho',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),

                          IconButton(
                            onPressed: () {
                              setState(() {
                                _quantidadesPorTamanhoKit.putIfAbsent(
                                  enxoval,
                                  () => <String, int>{},
                                );

                                final atual =
                                    _quantidadesPorTamanhoKit[enxoval]?[tamanho] ??
                                    0;

                                _quantidadesPorTamanhoKit[enxoval]![tamanho] =
                                    atual + 1;
                              });
                            },
                            icon: const Icon(
                              Icons.add_circle_outline,
                              color: verdeUnimed,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
            ],
          ],
        ),
      ),
    );
  }

  // ========================================================
  // CONSTRUÇÃO DA TELA
  // ========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F5),

      appBar: AppBar(
        // Fundo sólido para garantir contraste em diferentes temas Android.
        // O gradiente anterior podia ficar praticamente branco em alguns aparelhos.
        backgroundColor: verdeUnimed,
        surfaceTintColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 64,
        titleSpacing: 20,
        centerTitle: false,
        title: const Text(
          'Nova entrega',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: Colors.white,
            fontSize: 20,
            letterSpacing: 0.2,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // RESUMO VISUAL DA ENTREGA
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFE7F6ED), Color(0xFFF5FBF7)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFD8EDE0)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: const Icon(
                          Icons.inventory_2_rounded,
                          color: verdeUnimed,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Registro de enxovais',
                              style: TextStyle(
                                color: Color(0xFF176344),
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _camareiraFinal.isNotEmpty
                                  ? 'Responsável: $_camareiraFinal'
                                  : 'Preencha os dados para iniciar o registro.',
                              style: const TextStyle(
                                color: Color(0xFF587363),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                // ==================================================
                // IDENTIFICAÇÃO
                // ==================================================

                _tituloSecao('Identificação do colaborador'),

                // --------------------------------------------------
                // CAMAREIRA
                // --------------------------------------------------
                if (_camareiraFinal.isNotEmpty) ...[
                  TextFormField(
                    key: ValueKey(_camareiraFinal),
                    initialValue: _camareiraFinal,
                    readOnly: true,
                    decoration: InputDecoration(
                      labelText: 'Camareira',
                      prefixIcon: const Icon(
                        Icons.person_outline,
                        color: verdeUnimed,
                      ),
                      suffixIcon: const Icon(
                        Icons.verified_user,
                        color: verdeUnimed,
                      ),
                      filled: true,
                      fillColor: const Color(0xFFE8F5EE),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                  ),
                ] else ...[
                  _campoSelecao(
                    titulo: 'Camareira',
                    dica: 'Selecione a camareira',
                    icone: Icons.person_outline,
                    opcoes: _camareiras,
                    valor: _camareiraSelecionada,
                    aoAlterar: (valor) {
                      setState(() {
                        _camareiraSelecionada = valor;
                      });
                    },
                  ),
                ],

                const SizedBox(height: 14),

                // --------------------------------------------------
                // CARGO
                // --------------------------------------------------
                TextFormField(
                  controller: _cargoController,
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: 'Cargo',
                    prefixIcon: const Icon(
                      Icons.work_outline,
                      color: verdeUnimed,
                    ),
                    filled: true,
                    fillColor: const Color(0xFFE8F5EE),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // --------------------------------------------------
                // PERÍODO
                // --------------------------------------------------
                TextFormField(
                  key: ValueKey(_periodoSelecionado),
                  initialValue: _periodoSelecionado ?? _identificarPeriodo(),
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: 'Período automático',
                    prefixIcon: const Icon(Icons.schedule, color: verdeUnimed),
                    filled: true,
                    fillColor: const Color(0xFFE8F5EE),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                TextFormField(
                  readOnly: true,
                  initialValue:
                      '${DateTime.now().hour.toString().padLeft(2, '0')}:'
                      '${DateTime.now().minute.toString().padLeft(2, '0')}',
                  decoration: InputDecoration(
                    labelText: 'Horário atual',
                    prefixIcon: const Icon(
                      Icons.access_time,
                      color: verdeUnimed,
                    ),
                    filled: true,
                    fillColor: const Color(0xFFE8F5EE),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                // ==================================================
                // INFORMAÇÕES DA ENTREGA
                // ==================================================
                _tituloSecao('Informações da entrega'),

                // --------------------------------------------------
                // TIPO DE ENTREGA
                // --------------------------------------------------
                _campoSelecao(
                  titulo: 'Tipo de entrega',
                  dica: 'Selecione o tipo',
                  icone: Icons.category_outlined,
                  opcoes: _tiposEntrega,
                  valor: _tipoSelecionado,
                  aoAlterar: (valor) {
                    setState(() {
                      _kitEspecialSelecionado = null;

                      _quantidadesPorTamanhoKit.clear();

                      _tipoSelecionado = valor;

                      _itensEntrega.clear();

                      _enxovaisSelecionados.clear();

                      _quantidadesEnxoval.clear();

                      _tamanhosPorEnxoval.clear();

                      _tamanhosKit.clear();

                      _quantidadesPorTamanho.clear();

                      _confirmacaoKit = false;

                      _quantidadesKit.updateAll((chave, quantidade) => 0);
                    });
                  },
                ),

                const SizedBox(height: 14),

                // --------------------------------------------------
                // ANDAR
                // --------------------------------------------------
                _campoSelecao(
                  titulo: 'Andar',
                  dica: 'Selecione o andar',
                  icone: Icons.apartment,
                  opcoes: _andares,
                  valor: _andarSelecionado,
                  aoAlterar: (valor) {
                    setState(() {
                      _andarSelecionado = valor;
                      _leitoSelecionado = null;
                    });
                  },
                ),

                const SizedBox(height: 14),

                // --------------------------------------------------
                // LEITO
                // --------------------------------------------------
                _campoSelecao(
                  titulo: 'Leito',
                  dica: _andarSelecionado == null
                      ? 'Primeiro selecione o andar'
                      : 'Selecione o leito',
                  icone: Icons.bed_outlined,
                  opcoes: _leitosDisponiveis,
                  valor: _leitoSelecionado,
                  aoAlterar: (valor) {
                    setState(() {
                      _leitoSelecionado = valor;
                    });
                  },
                ),

                const SizedBox(height: 20),

                // ==================================================
                // KITS ESPECIAIS
                // ==================================================
                _tituloSecao('Kits especiais'),

                Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: _kitsEspeciais.map((kit) {
                        return CheckboxListTile(
                          title: Text(
                            kit,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          value: _kitEspecialSelecionado == kit,
                          activeColor: verdeUnimed,
                          onChanged: _salvando
                              ? null
                              : (valor) {
                                  setState(() {
                                    if (valor == true) {
                                      _kitEspecialSelecionado = kit;
                                    } else {
                                      _kitEspecialSelecionado = null;
                                    }

                                    _confirmacaoKit = false;

                                    _tamanhosKit.clear();

                                    _quantidadesPorTamanhoKit.clear();

                                    _quantidadesKit.updateAll(
                                      (chave, quantidade) => 0,
                                    );
                                  });
                                },
                        );
                      }).toList(),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                // ==================================================
                // INFORMAÇÕES DO ENXOVAL
                // ==================================================
                _tituloSecao('Informações do enxoval'),

                // ==================================================
                // KIT SELECIONADO
                // ==================================================
                if (_kitEspecialSelecionado != null) ...[
                  Text(
                    'Enxovais para $_kitEspecialSelecionado',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  ..._obterEnxovaisKit().map(_cardKit),

                  const SizedBox(height: 12),

                  // --------------------------------------------------
                  // TOTAL
                  // --------------------------------------------------
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5EE),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Total de peças: $_totalPecasKit',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: verdeUnimed,
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  // --------------------------------------------------
                  // CONFIRMAR KIT
                  // --------------------------------------------------
                  CheckboxListTile(
                    value: _confirmacaoKit,
                    activeColor: verdeUnimed,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: const Text(
                      'Confirmar e enviar todos os enxovais',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: const Text(
                      'Os itens com quantidade maior que zero '
                      'serão registrados.',
                    ),
                    onChanged: _salvando
                        ? null
                        : (valor) {
                            if (valor == true) {
                              setState(() {
                                _confirmacaoKit = true;
                              });

                              _enviarKit();
                            } else {
                              setState(() {
                                _confirmacaoKit = false;
                              });
                            }
                          },
                  ),
                ]
                // ==================================================
                // ENTREGA NORMAL
                // ==================================================
                else ...[
                  ..._enxovais.map(_cardNovoEnxoval),
                ],

                const SizedBox(height: 20),

                // ==================================================
                // OBSERVAÇÃO
                // ==================================================
                _campoTexto(
                  titulo: 'Observação',
                  dica: 'Observações adicionais (opcional)',
                  icone: Icons.notes,
                  controller: _observacaoController,
                  obrigatorio: false,
                  maxLinhas: 3,
                ),

                const SizedBox(height: 30),

                // ==================================================
                // BOTÃO REGISTRAR
                // ==================================================
                if (_kitEspecialSelecionado == null) ...[
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton.icon(
                      onPressed: _salvando ? null : _salvarEntrega,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: verdeUnimed,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: _salvando
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.save_outlined),
                      label: Text(
                        _salvando
                            ? 'Registrando itens...'
                            : 'Registrar entrega',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 20),

                const Center(
                  child: Text(
                    'Os dados serão enviados diretamente '
                    'para o banco de dados.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ========================================================
  // LIBERAR CONTROLLERS
  // ========================================================

  @override
  void dispose() {
    _cargoController.dispose();
    _quantidadeController.dispose();
    _observacaoController.dispose();

    super.dispose();
  }
}
