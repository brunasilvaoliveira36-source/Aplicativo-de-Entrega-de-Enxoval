import 'package:flutter/material.dart';

import '../models/entrega_model.dart';
import '../services/excel_service.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

// Tela responsável por:
// 1. Consultar todas as entregas.
// 2. Pesquisar registros.
// 3. Exibir os detalhes de cada entrega.
// 4. Atualizar o histórico.
// 5. Contabilizar registros.

class TelaHistorico extends StatefulWidget {
  const TelaHistorico({super.key});

  @override
  State<TelaHistorico> createState() => _TelaHistoricoState();
}

class _TelaHistoricoState extends State<TelaHistorico> {
  // Serviço responsável pelo armazenamento.
  final ExcelService _excelService = ExcelService();

  // Controlador da pesquisa.
  final TextEditingController _pesquisaController = TextEditingController();

  // Consulta do histórico.
  late Future<List<EntregaModel>> _futureEntregas;

  // Texto pesquisado.
  String _pesquisa = '';

  String _filtroCamareira = 'Todos';

  final List<String> _camareiras = [
    'Todos',
    'Aline Ferreira',
    'Cristiane Centurion',
    'Sandra Ojeda',
    'Renata Maidana',
    'Ana Paula',
    'Azenir Sanches',
    'Vera Lucia',
    'Lourdes Rezende',
  ];

  Future<List<EntregaModel>> _buscarEntregasDoDia() async {
    final hoje = DateTime.now();

    final dataHoje =
        '${hoje.year}-${hoje.month.toString().padLeft(2, '0')}-${hoje.day.toString().padLeft(2, '0')}';

    debugPrint('DATA CONSULTADA: $dataHoje');

    var consulta = Supabase.instance.client.from('entregas').select();

    if (_filtroCamareira != 'Todos') {
      consulta = consulta.eq('camareira', _filtroCamareira);
    }

    final dados = await consulta
        .order('data_entrega', ascending: false)
        .order('horario', ascending: false)
        .limit(100);

    return dados.map<EntregaModel>((item) {
      return EntregaModel(
        id: item['id'].toString(),
        entregaId: item['entrega_id'] ?? '',
        dataHora: DateTime.parse('${item['data_entrega']} ${item['horario']}'),
        colaborador: item['camareira'] ?? '',
        cargo: item['cargo'] ?? '',
        periodo: item['periodo'] ?? '',
        tipoEntrega: item['tipo_entrega'] ?? '',
        andar: item['andar'] ?? '',
        leito: item['leito'] ?? '',
        enxoval: item['enxoval'] ?? '',
        tamanho: item['tamanho'] ?? '',
        quantidade: item['quantidade'] ?? 0,
        observacao: item['observacao'] ?? '',
      );
    }).toList();
  }

  // Cor principal do aplicativo.
  static const Color verdeUnimed = Color(0xFF00995D);

  // ========================================================
  // SENHA PARA EXCLUIR TODOS OS REGISTROS
  // ========================================================
  //
  //
  //
  // Ela será solicitada antes da exclusão do histórico.
  // ========================================================

  static const String senhaExclusao = 'UnimedColaborador';

  @override
  void initState() {
    super.initState();
    _futureEntregas = _buscarEntregasDoDia();
  }

  @override
  void dispose() {
    _pesquisaController.dispose();
    super.dispose();
  }

  // ========================================================
  // 1. CARREGAR HISTÓRICO
  // ========================================================

  void _carregarHistorico() {
    if (!mounted) return;

    setState(() {
      _futureEntregas = _buscarEntregasDoDia();
    });
  }

  // ========================================================
  // 2. ATUALIZAR HISTÓRICO
  // ========================================================

  Future<void> _atualizarHistorico() async {
    if (!mounted) return;

    setState(() {
      _futureEntregas = _buscarEntregasDoDia();
    });

    try {
      await _futureEntregas;
    } catch (e) {
      debugPrint('$e');
    }
  }

  // ========================================================
  // EXCLUIR UM REGISTRO INDIVIDUAL

  // ========================================================
  // EXCLUIR UM REGISTRO INDIVIDUAL
  // ========================================================

  Future<void> _excluirEntrega(EntregaModel entrega) async {
    String senhaDigitada = '';
    bool senhaIncorreta = false;

    // ------------------------------------------------------
    // ETAPA 1: SOLICITAR SENHA
    // ------------------------------------------------------

    final senhaAutorizada = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (contextDialog, atualizarDialog) {
            return AlertDialog(
              title: const Text(
                'Acesso protegido',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lock_outline, color: verdeUnimed, size: 45),
                  const SizedBox(height: 15),
                  const Text(
                    'Informe a senha administrativa para excluir este registro.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    obscureText: true,
                    autofocus: true,
                    onChanged: (valor) {
                      senhaDigitada = valor;
                    },
                    decoration: InputDecoration(
                      labelText: 'Senha de autorização',
                      prefixIcon: const Icon(Icons.password),
                      errorText: senhaIncorreta
                          ? 'Senha incorreta! Tente novamente.'
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(false);
                  },
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: verdeUnimed,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    if (senhaDigitada.trim() == senhaExclusao) {
                      Navigator.of(dialogContext).pop(true);
                    } else {
                      atualizarDialog(() {
                        senhaIncorreta = true;
                      });
                    }
                  },
                  child: const Text('Continuar'),
                ),
              ],
            );
          },
        );
      },
    );

    if (!mounted || senhaAutorizada != true) return;

    // ------------------------------------------------------
    // ETAPA 2: CONFIRMAR O REGISTRO SELECIONADO
    // ------------------------------------------------------

    final confirmarExclusao = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Confirmar exclusão?',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: Colors.red,
                size: 55,
              ),
              const SizedBox(height: 15),
              const Text(
                'Você está prestes a excluir permanentemente este registro:',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 15),
              Text(
                'Enxoval: ${entrega.enxoval}\n'
                'Colaborador: ${entrega.colaborador}\n'
                'Andar: ${entrega.andar}\n'
                'Leito: ${entrega.leito}\n'
                'Quantidade: ${entrega.quantidade}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              const Text(
                'Essa ação não poderá ser desfeita.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.red),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancelar'),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.delete_forever),
              label: const Text('Excluir registro'),
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
            ),
          ],
        );
      },
    );

    if (!mounted || confirmarExclusao != true) return;

    // ------------------------------------------------------
    // ETAPA 3: EXCLUIR NO SUPABASE E NO EXCEL
    // ------------------------------------------------------

    try {
      // Primeiro verifica quantas linhas possuem esse ID.
      // Se houver mais de uma, interrompe para evitar
      // excluir registros diferentes por engano.
      debugPrint('==========================');
      debugPrint('EXCLUSAO');
      debugPrint('ID LOCAL: ${entrega.id}');
      debugPrint('ENTREGA ID: ${entrega.entregaId}');
      debugPrint('==========================');

      final registrosSupabase = await Supabase.instance.client
          .from('entregas')
          .select('entrega_id')
          .eq('entrega_id', entrega.entregaId)
          .limit(2);

      if (registrosSupabase.length > 1) {
        throw Exception(
          'O identificador está associado a mais de um registro no Supabase. '
          'Nenhuma exclusão foi realizada.',
        );
      }

      // Se existir uma linha no Supabase, exclui somente ela.
      if (registrosSupabase.isNotEmpty) {
        await Supabase.instance.client
            .from('entregas')
            .delete()
            .eq('entrega_id', entrega.entregaId);

        debugPrint('Registro removido do Supabase: ${entrega.entregaId}');
      }

      // Depois exclui somente a linha correspondente no Excel.
      //await _excelService.excluirEntrega(entrega.id);

      if (!mounted) return;

      // Atualiza o histórico na tela.
      await _atualizarHistorico();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registro excluído com sucesso!'),
          backgroundColor: verdeUnimed,
        ),
      );
    } catch (erro) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao excluir registro: $erro'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ========================================================
  // 3. SOLICITAR SENHA E EXCLUIR TODOS OS REGISTROS
  // ========================================================

  // ========================================================
  // 3. SOLICITAR SENHA E EXCLUIR TODOS OS REGISTROS
  // ========================================================

  Future<void> _excluirTodosRegistros() async {
    // Senha digitada pelo usuário.
    String senhaDigitada = '';

    // Controla a mensagem de senha incorreta.
    bool senhaIncorreta = false;

    // ======================================================
    // PRIMEIRA ETAPA: SOLICITAR E VALIDAR A SENHA
    // ======================================================

    final senhaAutorizada = await showDialog<bool>(
      context: context,
      barrierDismissible: false,

      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (contextDialog, atualizarDialog) {
            return AlertDialog(
              title: const Text(
                'Acesso protegido',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lock_outline, color: verdeUnimed, size: 45),

                  const SizedBox(height: 15),

                  const Text(
                    'Informe a senha para continuar com a exclusão de todos os registros.',
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 20),

                  TextField(
                    obscureText: true,
                    autofocus: true,

                    onChanged: (valor) {
                      senhaDigitada = valor;
                    },

                    onSubmitted: (_) {
                      if (senhaDigitada.trim() == senhaExclusao) {
                        Navigator.of(dialogContext).pop(true);
                      } else {
                        atualizarDialog(() {
                          senhaIncorreta = true;
                        });
                      }
                    },

                    decoration: InputDecoration(
                      labelText: 'Senha de autorização',
                      prefixIcon: const Icon(Icons.password),

                      errorText: senhaIncorreta
                          ? 'Senha incorreta! Tente novamente.'
                          : null,

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),

              actions: [
                // CANCELAR
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(false);
                  },
                  child: const Text('Cancelar'),
                ),

                // VALIDAR SENHA
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: verdeUnimed,
                    foregroundColor: Colors.white,
                  ),

                  onPressed: () {
                    if (senhaDigitada.trim() == senhaExclusao) {
                      // Senha correta.
                      Navigator.of(dialogContext).pop(true);
                    } else {
                      // Senha incorreta.
                      atualizarDialog(() {
                        senhaIncorreta = true;
                      });
                    }
                  },

                  child: const Text('Continuar'),
                ),
              ],
            );
          },
        );
      },
    );

    // Se cancelou ou saiu da tela, encerra.
    if (!mounted || senhaAutorizada != true) return;

    // ======================================================
    // SEGUNDA ETAPA: CONFIRMAR A EXCLUSÃO
    // ======================================================

    final confirmarExclusao = await showDialog<bool>(
      context: context,
      barrierDismissible: false,

      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Confirmar exclusão?',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          content: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.red, size: 55),

              SizedBox(height: 15),

              Text(
                'ATENÇÃO!\n\n'
                'Todos os registros de entregas armazenados neste aparelho '
                'serão excluídos permanentemente.\n\n'
                'Essa ação não poderá ser desfeita.',
                textAlign: TextAlign.center,
              ),
            ],
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancelar'),
            ),

            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),

              icon: const Icon(Icons.delete_forever),

              label: const Text('Excluir tudo'),

              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
            ),
          ],
        );
      },
    );

    // Não continua se a pessoa cancelar.
    if (!mounted || confirmarExclusao != true) return;

    // ======================================================
    // TERCEIRA ETAPA: EXECUTAR A EXCLUSÃO
    // ======================================================

    try {
      // Executa a exclusão no Excel.
      await _excelService.excluirTodosRegistros();

      if (!mounted) return;

      // Atualiza o histórico.
      await _atualizarHistorico();

      if (!mounted) return;

      // Informa o sucesso.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Todos os registros foram excluídos com sucesso!'),
          backgroundColor: verdeUnimed,
        ),
      );
    } catch (erro) {
      if (!mounted) return;

      // Informa o erro.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao excluir os registros: $erro'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  static final Map<String, List<String>> _leitosPorAndar = {
    '1': ['1', '2', '3', '4', '5', '6', '7', '8', '9', '10'],

    '2': ['UTI 01', 'UTI 02', 'UCO'],

    '3': [
      'UTI MISTA',
      'LACTARIO',
      '301',
      '302',
      ...List.generate(36, (index) {
        final quarto = (index ~/ 2) + 3;
        final leito = (index % 2) + 1;
        return '3${quarto.toString().padLeft(2, '0')} - $leito';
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

    '5': [
      '501',
      '502',
      ...List.generate(36, (index) {
        final quarto = (index ~/ 2) + 3;
        final leito = (index % 2) + 1;
        return '5${quarto.toString().padLeft(2, '0')} - $leito';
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
  // 3. EDITAR ENTREGA
  // ========================================================

  Future<void> _editarEntrega(EntregaModel entrega) async {
    // Controladores preenchidos com os dados atuais.
    final colaboradorController = TextEditingController(
      text: entrega.colaborador,
    );

    final cargoController = TextEditingController(text: entrega.cargo);

    final periodoController = TextEditingController(text: entrega.periodo);

    final tipoController = TextEditingController(text: entrega.tipoEntrega);

    final andarController = TextEditingController(text: entrega.andar);

    final leitoController = TextEditingController(text: entrega.leito);
    String andarSelecionado = entrega.andar;
    String leitoSelecionado = entrega.leito;

    final enxovalController = TextEditingController(text: entrega.enxoval);

    final tamanhoController = TextEditingController(text: entrega.tamanho);

    final quantidadeController = TextEditingController(
      text: entrega.quantidade.toString(),
    );

    final observacaoController = TextEditingController(
      text: entrega.observacao,
    );

    final formularioKey = GlobalKey<FormState>();

    // Campo reutilizável do formulário.
    Widget campoTexto(
      TextEditingController controller,
      String titulo, {
      bool obrigatorio = true,
      TextInputType teclado = TextInputType.text,
    }) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: TextFormField(
          controller: controller,
          keyboardType: teclado,
          decoration: InputDecoration(
            labelText: titulo,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
          validator: (valor) {
            if (obrigatorio && (valor == null || valor.trim().isEmpty)) {
              return 'Informe $titulo.';
            }

            return null;
          },
        ),
      );
    }

    final EntregaModel? entregaAtualizada = await showDialog<EntregaModel>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Editar registro',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Form(
                key: formularioKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5EE),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Colaborador: ${entrega.colaborador}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),

                          const SizedBox(height: 6),

                          Text('Cargo: ${entrega.cargo}'),

                          const SizedBox(height: 6),

                          Text('Período: ${entrega.periodo}'),

                          const SizedBox(height: 6),

                          Text('Tipo de entrega: ${entrega.tipoEntrega}'),
                        ],
                      ),
                    ),

                    StatefulBuilder(
                      builder: (context, atualizarLeito) {
                        final leitosDisponiveis =
                            _leitosPorAndar[andarSelecionado] ?? [];

                        return Column(
                          children: [
                            DropdownButtonFormField<String>(
                              value: andarSelecionado,
                              decoration: InputDecoration(
                                labelText: 'Andar',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              items: const [
                                DropdownMenuItem(value: '1', child: Text('1')),

                                DropdownMenuItem(value: '2', child: Text('2')),

                                DropdownMenuItem(value: '3', child: Text('3')),

                                DropdownMenuItem(value: '4', child: Text('4')),

                                DropdownMenuItem(value: '5', child: Text('5')),

                                DropdownMenuItem(value: '6', child: Text('6')),

                                DropdownMenuItem(value: '7', child: Text('7')),
                              ],
                              onChanged: (valor) {
                                atualizarLeito(() {
                                  andarSelecionado = valor ?? '';

                                  leitoSelecionado = '';

                                  andarController.text = andarSelecionado;

                                  leitoController.clear();
                                });
                              },
                            ),

                            const SizedBox(height: 14),

                            DropdownButtonFormField<String>(
                              value: leitoSelecionado.isEmpty
                                  ? null
                                  : leitoSelecionado,
                              decoration: InputDecoration(
                                labelText: 'Leito',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              items: leitosDisponiveis.map((leito) {
                                return DropdownMenuItem<String>(
                                  value: leito,
                                  child: Text(leito),
                                );
                              }).toList(),
                              onChanged: (valor) {
                                atualizarLeito(() {
                                  leitoSelecionado = valor ?? '';

                                  leitoController.text = valor ?? '';
                                });
                              },
                            ),
                          ],
                        );
                      },
                    ),

                    DropdownButtonFormField<String>(
                      value: enxovalController.text,
                      decoration: InputDecoration(
                        labelText: 'Enxoval',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Lençol Liso',
                          child: Text('Lençol Liso'),
                        ),
                        DropdownMenuItem(
                          value: 'Toalha',
                          child: Text('Toalha'),
                        ),
                        DropdownMenuItem(
                          value: 'Fronha de posicionador',
                          child: Text('Fronha de posicionador'),
                        ),
                        DropdownMenuItem(
                          value: 'Traçado',
                          child: Text('Traçado'),
                        ),
                        DropdownMenuItem(
                          value: 'Impermeável',
                          child: Text('Impermeável'),
                        ),
                        DropdownMenuItem(
                          value: 'Camisola',
                          child: Text('Camisola'),
                        ),
                        DropdownMenuItem(
                          value: 'Pijama',
                          child: Text('Pijama'),
                        ),
                        DropdownMenuItem(value: 'Short', child: Text('Short')),
                        DropdownMenuItem(
                          value: 'Kit Higiene',
                          child: Text('Kit Higiene'),
                        ),
                        DropdownMenuItem(
                          value: 'Sabonete',
                          child: Text('Sabonete'),
                        ),
                        DropdownMenuItem(value: 'Manta', child: Text('Manta')),
                        DropdownMenuItem(
                          value: 'Lençol Ped',
                          child: Text('Lençol Ped'),
                        ),
                        DropdownMenuItem(
                          value: 'Manta Ped',
                          child: Text('Manta Ped'),
                        ),
                        DropdownMenuItem(
                          value: 'Cueiro',
                          child: Text('Cueiro'),
                        ),
                        DropdownMenuItem(
                          value: 'Fronha de posicionador',
                          child: Text('Fronha de posicionador'),
                        ),
                        DropdownMenuItem(
                          value: 'Faixa de contenção',
                          child: Text('Faixa de contenção'),
                        ),
                        DropdownMenuItem(
                          value: 'Salete',
                          child: Text('Salete'),
                        ),
                        DropdownMenuItem(
                          value: 'Travesseiro',
                          child: Text('Travesseiro'),
                        ),
                      ],
                      onChanged: (valor) {
                        enxovalController.text = valor ?? '';
                      },
                    ),

                    DropdownButtonFormField<String>(
                      value: tamanhoController.text.isEmpty
                          ? null
                          : tamanhoController.text,
                      decoration: InputDecoration(
                        labelText: 'Tamanho',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'P', child: Text('P')),
                        DropdownMenuItem(value: 'M', child: Text('M')),
                        DropdownMenuItem(value: 'G', child: Text('G')),
                        DropdownMenuItem(value: 'GG', child: Text('GG')),
                        DropdownMenuItem(value: 'EXG', child: Text('EXG')),
                        DropdownMenuItem(value: 'XGG', child: Text('XGG')),
                        DropdownMenuItem(value: 'XXGG', child: Text('XXGG')),
                        DropdownMenuItem(value: 'EXGG', child: Text('EXGG')),
                        DropdownMenuItem(value: '3G', child: Text('3G')),
                        DropdownMenuItem(value: '4G', child: Text('4G')),
                        DropdownMenuItem(
                          value: 'ESPECIAL',
                          child: Text('ESPECIAL'),
                        ),
                        DropdownMenuItem(value: 'ÚNICO', child: Text('ÚNICO')),
                        DropdownMenuItem(
                          value: '2 ANOS',
                          child: Text('2 ANOS'),
                        ),
                        DropdownMenuItem(
                          value: '4 ANOS',
                          child: Text('4 ANOS'),
                        ),
                        DropdownMenuItem(
                          value: '6 ANOS',
                          child: Text('6 ANOS'),
                        ),
                        DropdownMenuItem(
                          value: '8 ANOS',
                          child: Text('8 ANOS'),
                        ),
                        DropdownMenuItem(
                          value: '10 ANOS',
                          child: Text('10 ANOS'),
                        ),
                        DropdownMenuItem(
                          value: '12 ANOS',
                          child: Text('12 ANOS'),
                        ),
                        DropdownMenuItem(
                          value: '14 ANOS',
                          child: Text('14 ANOS'),
                        ),
                      ],
                      onChanged: (valor) {
                        tamanhoController.text = valor ?? '';
                      },
                    ),

                    campoTexto(
                      quantidadeController,
                      'Quantidade',
                      teclado: TextInputType.number,
                    ),

                    campoTexto(
                      observacaoController,
                      'Observação',
                      obrigatorio: false,
                    ),
                  ],
                ),
              ),
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancelar'),
            ),

            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: verdeUnimed,
                foregroundColor: Colors.white,
              ),

              icon: const Icon(Icons.save),

              label: const Text('Salvar alterações'),

              onPressed: () {
                if (!formularioKey.currentState!.validate()) {
                  return;
                }

                final quantidade = int.tryParse(
                  quantidadeController.text.trim(),
                );

                if (quantidade == null || quantidade <= 0) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text('Informe uma quantidade maior que zero.'),
                    ),
                  );
                  return;
                }

                // Cria o objeto atualizado preservando os IDs
                // e a data original do registro.
                final novaEntrega = EntregaModel(
                  id: entrega.id,
                  entregaId: entrega.entregaId,
                  dataHora: entrega.dataHora,
                  colaborador: entrega.colaborador,

                  cargo: entrega.cargo,

                  periodo: entrega.periodo,

                  tipoEntrega: entrega.tipoEntrega,
                  andar: andarController.text.trim(),
                  leito: leitoController.text.trim(),
                  enxoval: enxovalController.text.trim(),
                  tamanho: tamanhoController.text.trim(),
                  quantidade: quantidade,
                  observacao: observacaoController.text.trim(),
                );

                FocusScope.of(dialogContext).unfocus();

                Navigator.pop(dialogContext, novaEntrega);
              },
            ),
          ],
        );
      },
    );

    // Libera os controladores.
    Future.delayed(const Duration(milliseconds: 300), () {
      colaboradorController.dispose();
      cargoController.dispose();
      periodoController.dispose();
      tipoController.dispose();
      andarController.dispose();
      leitoController.dispose();
      enxovalController.dispose();
      tamanhoController.dispose();
      quantidadeController.dispose();
      observacaoController.dispose();
    });

    // Se cancelou, não altera nada.
    if (entregaAtualizada == null) return;

    // Atualiza a linha original do Excel.
    try {
      // Atualiza no Excel
      //await _excelService.atualizarEntrega(entregaAtualizada);

      // Atualiza no Supabase
      try {
        debugPrint('TAMANHO ANTES DO UPDATE: ${entregaAtualizada.tamanho}');
        debugPrint('====================');
        debugPrint('ID LOCAL: ${entregaAtualizada.id}');
        debugPrint('ENTREGA ID LOCAL: ${entregaAtualizada.entregaId}');
        debugPrint('====================');

        final resultado = await Supabase.instance.client
            .from('entregas')
            .update({
              'camareira': entregaAtualizada.colaborador,
              'cargo': entregaAtualizada.cargo,
              'periodo': entregaAtualizada.periodo,
              'tipo_entrega': entregaAtualizada.tipoEntrega,
              'andar': entregaAtualizada.andar,
              'leito': entregaAtualizada.leito,
              'enxoval': entregaAtualizada.enxoval,
              'tamanho': entregaAtualizada.tamanho,
              'quantidade': entregaAtualizada.quantidade,
              'observacao': entregaAtualizada.observacao,
            })
            .eq('entrega_id', entregaAtualizada.entregaId)
            .select();

        debugPrint('RESULTADO UPDATE: $resultado');
      } catch (e) {
        debugPrint('Erro ao atualizar no Supabase: $e');
      }

      if (!mounted) return;

      // Atualiza a lista na tela
      await _atualizarHistorico();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registro atualizado com sucesso!'),
          backgroundColor: verdeUnimed,
        ),
      );
    } catch (erro) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao atualizar registro: $erro'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ========================================================
  // 3. FORMATAR DATA
  // ========================================================

  String _formatarData(DateTime data) {
    String dois(int valor) => valor.toString().padLeft(2, '0');

    return '${dois(data.day)}/${dois(data.month)}/${data.year} '
        '${dois(data.hour)}:${dois(data.minute)}';
  }

  // ========================================================
  // 4. PESQUISAR ENTREGAS
  // ========================================================

  List<EntregaModel> _filtrarEntregas(List<EntregaModel> entregas) {
    if (_pesquisa.trim().isEmpty) {
      return entregas;
    }

    final pesquisa = _pesquisa.toLowerCase().trim();

    return entregas.where((entrega) {
      return entrega.colaborador.toLowerCase().contains(pesquisa) ||
          entrega.enxoval.toLowerCase().contains(pesquisa) ||
          entrega.leito.toLowerCase().contains(pesquisa) ||
          entrega.andar.toLowerCase().contains(pesquisa) ||
          entrega.tipoEntrega.toLowerCase().contains(pesquisa) ||
          entrega.entregaId.toLowerCase().contains(pesquisa) ||
          entrega.tamanho.toLowerCase().contains(pesquisa);
    }).toList();
  }

  // ========================================================
  // 5. CAMPO DE INFORMAÇÃO
  // ========================================================

  Widget _informacao(IconData icone, String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, size: 18, color: verdeUnimed),
          const SizedBox(width: 9),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 13, color: Colors.black87),
                children: [
                  TextSpan(
                    text: '$titulo: ',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: valor.isEmpty ? '-' : valor),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ========================================================
  // 6. CARTÃO DE ENTREGA
  // ========================================================

  Widget _cartaoEntrega(EntregaModel entrega) {
    Widget detalhe(IconData icone, String titulo, String valor) {
      if (valor.trim().isEmpty) return const SizedBox.shrink();

      return Padding(
        padding: const EdgeInsets.only(bottom: 9),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icone, size: 17, color: verdeUnimed),
            const SizedBox(width: 9),
            SizedBox(
              width: 104,
              child: Text(
                titulo,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF78847D),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Expanded(
              child: Text(
                valor,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF26332C),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFFE6EDE8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 13,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    color: verdeUnimed.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.local_laundry_service_rounded,
                    color: verdeUnimed,
                    size: 23,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entrega.enxoval,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF26332C),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatarData(entrega.dataHora),
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF78847D),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5EE),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '${entrega.quantidade}',
                        style: const TextStyle(
                          color: verdeUnimed,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text(
                        'PEÇAS',
                        style: TextStyle(
                          color: verdeUnimed,
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 13),
              child: Divider(height: 1, color: Color(0xFFEDF1EE)),
            ),
            detalhe(Icons.person_outline_rounded, 'Colaborador', entrega.colaborador),
            detalhe(Icons.badge_outlined, 'Cargo', entrega.cargo),
            detalhe(Icons.category_outlined, 'Tipo de entrega', entrega.tipoEntrega),
            detalhe(Icons.apartment_rounded, 'Andar', entrega.andar),
            detalhe(Icons.bed_outlined, 'Leito', entrega.leito),
            if (entrega.tamanho.trim().isNotEmpty)
              detalhe(Icons.straighten_rounded, 'Tamanho', entrega.tamanho),
            detalhe(Icons.schedule_rounded, 'Período', entrega.periodo),
            if (entrega.observacao.trim().isNotEmpty)
              detalhe(Icons.notes_rounded, 'Observação', entrega.observacao),
            const SizedBox(height: 5),
            Container(
              padding: const EdgeInsets.only(top: 10),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: Color(0xFFEDF1EE)),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'ID: ${entrega.id}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xFF9AA59E),
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _editarEntrega(entrega),
                    icon: const Icon(Icons.edit_outlined, size: 17),
                    label: const Text('Editar'),
                    style: TextButton.styleFrom(
                      foregroundColor: verdeUnimed,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _excluirEntrega(entrega),
                    icon: const Icon(Icons.delete_outline_rounded, size: 17),
                    label: const Text('Excluir'),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.red.shade600,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ========================================================
  // RESUMO DOS REGISTROS
  // ========================================================

  Widget _resumo(int quantidade, int total) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF00995D), Color(0xFF007A4B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              color: Colors.white,
              size: 25,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'REGISTROS DE ENTREGAS',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.7,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '$quantidade ${quantidade == 1 ? 'registro' : 'registros'}'
                  '${quantidade != total ? ' de $total' : ''}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.cloud_done_rounded, color: Colors.white70, size: 23),
        ],
      ),
    );
  }

  // ========================================================
  // 8. TELA PRINCIPAL
  // ========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F7F5),
      appBar: AppBar(
        backgroundColor: verdeUnimed,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Histórico de Entregas',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Excluir todos os registros',
            onPressed: _excluirTodosRegistros,
            icon: const Icon(Icons.delete_sweep_outlined),
          ),
          IconButton(
            tooltip: 'Atualizar histórico',
            onPressed: _carregarHistorico,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 17, 16, 10),
              child: TextField(
                controller: _pesquisaController,
                onChanged: (valor) {
                  setState(() {
                    _pesquisa = valor;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Pesquisar enxoval, colaborador, leito...',
                  hintStyle: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF9AA59E),
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: verdeUnimed,
                  ),
                  suffixIcon: _pesquisa.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _pesquisaController.clear();
                            setState(() {
                              _pesquisa = '';
                            });
                          },
                          icon: const Icon(Icons.close_rounded),
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 15),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Color(0xFFE5ECE7)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: Color(0xFFE5ECE7)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(
                      color: verdeUnimed,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 48,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
                scrollDirection: Axis.horizontal,
                itemCount: _camareiras.length,
                separatorBuilder: (_, __) => const SizedBox(width: 7),
                itemBuilder: (context, index) {
                  final nome = _camareiras[index];
                  final selecionado = _filtroCamareira == nome;

                  return ChoiceChip(
                    label: Text(nome),
                    selected: selecionado,
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      color: selecionado ? Colors.white : const Color(0xFF526158),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                    selectedColor: verdeUnimed,
                    backgroundColor: Colors.white,
                    side: BorderSide(
                      color: selecionado
                          ? verdeUnimed
                          : const Color(0xFFE2EAE4),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                    onSelected: (_) {
                      setState(() {
                        _filtroCamareira = nome;
                        _futureEntregas = _buscarEntregasDoDia();
                      });
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: FutureBuilder<List<EntregaModel>>(
                future: _futureEntregas,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: verdeUnimed),
                    );
                  }

                  if (snapshot.hasError) {
                    return ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(24),
                      children: [
                        const SizedBox(height: 45),
                        const Icon(
                          Icons.cloud_off_rounded,
                          color: Colors.redAccent,
                          size: 52,
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Não foi possível carregar o histórico.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF26332C),
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          '${snapshot.error}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF78847D),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: ElevatedButton.icon(
                            onPressed: _carregarHistorico,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: verdeUnimed,
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Tentar novamente'),
                          ),
                        ),
                      ],
                    );
                  }

                  final todasEntregas = snapshot.data ?? <EntregaModel>[];
                  final entregas = _filtrarEntregas(todasEntregas)
                    ..sort((a, b) => b.dataHora.compareTo(a.dataHora));

                  if (todasEntregas.isEmpty) {
                    return RefreshIndicator(
                      color: verdeUnimed,
                      onRefresh: _atualizarHistorico,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(25),
                        children: const [
                          SizedBox(height: 65),
                          Icon(
                            Icons.inventory_2_outlined,
                            size: 65,
                            color: Color(0xFFB5C1B9),
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Nenhuma entrega encontrada',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF26332C),
                            ),
                          ),
                          SizedBox(height: 7),
                          Text(
                            'As entregas registradas aparecerão aqui.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF78847D),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    color: verdeUnimed,
                    onRefresh: _atualizarHistorico,
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
                      itemCount: entregas.length + 2,
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 15),
                            child: _resumo(entregas.length, todasEntregas.length),
                          );
                        }

                        if (index == 1) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(
                              _pesquisa.isNotEmpty
                                  ? 'Resultados da pesquisa'
                                  : 'Entregas registradas',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF26332C),
                              ),
                            ),
                          );
                        }

                        return _cartaoEntrega(entregas[index - 2]);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
