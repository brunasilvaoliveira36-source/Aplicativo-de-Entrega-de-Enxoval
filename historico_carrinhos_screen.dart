
import 'package:flutter/material.dart';

import '../models/carrinho_enxovais_model.dart';
import '../services/carrinho_enxovais_service.dart';
import '../services/exportacao_carrinho_excel.dart';


// Histórico, edição e exclusão protegida dos carrinhos.
// CORREÇÃO: O formulário de edição agora é um StatefulWidget
// independente. Seus TextEditingControllers são descartados
// somente no dispose() do próprio formulário.
// ==========================================================

class HistoricoCarrinhosScreen extends StatefulWidget {
  const HistoricoCarrinhosScreen({super.key});

  @override
  State<HistoricoCarrinhosScreen> createState() =>
      _HistoricoCarrinhosScreenState();
}

class _HistoricoCarrinhosScreenState
    extends State<HistoricoCarrinhosScreen> {
  static const Color verdeUnimed = Color(0xFF00995D);
  static const Color fundo = Color(0xFFF3F7F5);
  static const Color textoPrincipal = Color(0xFF26332C);
  static const Color textoSecundario = Color(0xFF78847D);

  // É possível alterar a senha embutida no aplicativo
  // Atenção: senha embutida no aplicativo é uma proteção básica,
  // não substitui autenticação segura em um servidor.
  static const String senhaAdministrador = '123456';

  final CarrinhoEnxovaisService _service =
      CarrinhoEnxovaisService();

  final ExportacaoCarrinhoExcel _exportacao =
      ExportacaoCarrinhoExcel();

  final TextEditingController _pesquisaController =
      TextEditingController();

  List<CarrinhoEnxovaisModel> _carrinhos = [];

  bool _carregando = true;
  bool _exportando = false;

  String _pesquisa = '';

  @override
  void initState() {
    super.initState();
    _carregarCarrinhos();
  }

  @override
  void dispose() {
    _pesquisaController.dispose();
    super.dispose();
  }

  // ========================================================
  // CARREGAR CARRINHOS
  // ========================================================

  Future<void> _carregarCarrinhos() async {
    try {
      final registros = await _service.listarCarrinhos();

      if (!mounted) return;

      setState(() {
        _carrinhos = registros;
        _carregando = false;
      });
    } catch (erro) {
      if (!mounted) return;

      setState(() {
        _carregando = false;
      });

      _mensagem(
        'Erro ao carregar carrinhos: $erro',
        erro: true,
      );
    }
  }

  // ========================================================
  // MENSAGENS
  // ========================================================

  void _mensagem(String mensagem, {bool erro = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor: erro ? Colors.red : verdeUnimed,
      ),
    );
  }

  // ========================================================
  // PESQUISA
  // ========================================================

  List<CarrinhoEnxovaisModel> get _carrinhosFiltrados {
    final termo = _pesquisa.trim().toLowerCase();

    if (termo.isEmpty) {
      return _carrinhos;
    }

    return _carrinhos.where((carrinho) {
      return carrinho.numeroCarrinho.toLowerCase().contains(termo) ||
          carrinho.camareira.toLowerCase().contains(termo);
    }).toList();
  }

  // ========================================================
  // FORMATAR DATA
  // ========================================================

  String _formatarData(DateTime data) {
    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');
    final hora = data.hour.toString().padLeft(2, '0');
    final minuto = data.minute.toString().padLeft(2, '0');

    return '$dia/$mes/${data.year} às $hora:$minuto';
  }

  // ========================================================
  // EXCLUSÃO COM SENHA
  // ========================================================

  Future<void> _excluirCarrinho(
    CarrinhoEnxovaisModel carrinho,
  ) async {
    final autorizado = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _DialogoSenhaExclusao(
        numeroCarrinho: carrinho.numeroCarrinho,
        senhaCorreta: senhaAdministrador,
      ),
    );

    if (autorizado != true || !mounted) return;

    try {
      await _service.excluirCarrinho(carrinho.id);

      if (!mounted) return;

      await _carregarCarrinhos();

      if (!mounted) return;

      _mensagem('Carrinho excluído com sucesso.');
    } catch (erro) {
      if (!mounted) return;

      _mensagem(
        'Erro ao excluir carrinho: $erro',
        erro: true,
      );
    }
  }

  // ========================================================
  // EDITAR CARRINHO
  // ========================================================

  Future<void> _editarCarrinho(
    CarrinhoEnxovaisModel carrinho,
  ) async {
    // Abre o formulário independente.
    //
    // Os controladores de texto não ficam mais nesta tela.
    // O próprio EditarCarrinhoSheet controla seu ciclo de vida.

    final salvo = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return _EditarCarrinhoSheet(
          carrinho: carrinho,
          service: _service,
        );
      },
    );

    // Só atualiza a tela se o formulário confirmou o salvamento.
    if (salvo == true && mounted) {
      await _carregarCarrinhos();

      if (!mounted) return;

      _mensagem('Carrinho atualizado com sucesso.');
    }
  }

  // ========================================================
  // EXPORTAR EXCEL
  // ========================================================

  Future<void> _exportarExcel() async {
    if (_carrinhos.isEmpty) {
      _mensagem('Não existem carrinhos para exportar.');
      return;
    }

    setState(() {
      _exportando = true;
    });

    try {
      await _exportacao.exportar(_carrinhos);

      if (!mounted) return;

      _mensagem('Arquivo Excel preparado para compartilhamento.');
    } catch (erro) {
      if (!mounted) return;

      _mensagem(
        'Erro ao exportar Excel: $erro',
        erro: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _exportando = false;
        });
      }
    }
  }

  // ========================================================
  // DETALHES DO CARRINHO
  // ========================================================

  void _mostrarDetalhes(CarrinhoEnxovaisModel carrinho) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          padding: const EdgeInsets.all(22),
          constraints: BoxConstraints(
            maxHeight:
                MediaQuery.of(sheetContext).size.height * 0.85,
          ),
          decoration: const BoxDecoration(
            color: fundo,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(25),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Text(
                'Carrinho ${carrinho.numeroCarrinho}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: textoPrincipal,
                ),
              ),

              const SizedBox(height: 8),

              Text('Camareira: ${carrinho.camareira}'),

              Text(
                'Data: ${_formatarData(carrinho.criadoEm)}',
              ),

              const SizedBox(height: 20),

              const Text(
                'Itens registrados',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: carrinho.itens.length,
                  separatorBuilder: (_, _,) =>
                      const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = carrinho.itens[index];

                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFFE6F4EC),
                        child: Icon(
                          Icons.inventory_2_outlined,
                          color: verdeUnimed,
                        ),
                      ),
                      title: Text(
                        item.nome,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        'Tamanho: ${item.tamanho ?? '-'}',
                      ),
                      trailing: Text(
                        '${item.quantidade} un.',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: verdeUnimed,
                        ),
                      ),
                    );
                  },
                ),
              ),

              if ((carrinho.observacao ?? '').trim().isNotEmpty) ...[
                const SizedBox(height: 15),

                const Text(
                  'Observação',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(carrinho.observacao!),
              ],

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: verdeUnimed,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(sheetContext);
                  },
                  child: const Text('Fechar'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ========================================================
  // CARTÃO DO CARRINHO
  // ========================================================

  Widget _cartaoCarrinho(
    CarrinhoEnxovaisModel carrinho,
  ) {
    final quantidadeItens = carrinho.itens.fold<int>(
      0,
      (total, item) => total + item.quantidade,
    );

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 13),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: BorderSide(
          color: const Color(0xFFE5ECE7),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(19),
        onTap: () => _mostrarDetalhes(carrinho),
        child: Padding(
          padding: const EdgeInsets.all(17),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: verdeUnimed.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(
                      Icons.shopping_cart_outlined,
                      color: verdeUnimed,
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Carrinho ${carrinho.numeroCarrinho}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: textoPrincipal,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          carrinho.camareira,
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),

                  IconButton(
                    tooltip: 'Editar carrinho',
                    onPressed: () => _editarCarrinho(carrinho),
                    icon: const Icon(
                      Icons.edit_outlined,
                      color: verdeUnimed,
                    ),
                  ),

                  IconButton(
                    tooltip: 'Excluir carrinho (senha necessária)',
                    onPressed: () => _excluirCarrinho(carrinho),
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.redAccent,
                    ),
                  ),
                ],
              ),

              const Divider(height: 25),

              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 15,
                    color: Colors.grey,
                  ),

                  const SizedBox(width: 7),

                  Expanded(
                    child: Text(
                      _formatarData(carrinho.criadoEm),
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                    ),
                  ),

                  Text(
                    '$quantidadeItens unidades',
                    style: const TextStyle(
                      color: verdeUnimed,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              Row(
                children: [
                  Text(
                    '${carrinho.itens.length} tipos de enxoval',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black54,
                    ),
                  ),

                  const Spacer(),

                  const Text(
                    'Ver detalhes',
                    style: TextStyle(
                      fontSize: 12,
                      color: verdeUnimed,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(width: 5),

                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 12,
                    color: verdeUnimed,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ========================================================
  // CONSTRUÇÃO DA TELA
  // ========================================================

  @override
  Widget build(BuildContext context) {
    final filtrados = _carrinhosFiltrados;

    return Scaffold(
      backgroundColor: fundo,

      appBar: AppBar(
        backgroundColor: verdeUnimed,
        foregroundColor: Colors.white,
        title: const Text(
          'Histórico de Carrinhos',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Exportar Excel',
            onPressed: _exportando ? null : _exportarExcel,
            icon: _exportando
                ? const SizedBox(
                    width: 21,
                    height: 21,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(
                    Icons.file_download_outlined,
                  ),
          ),
        ],
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              18,
              18,
              18,
              12,
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(19),
                    border: Border.all(color: const Color(0xFFE5ECE7)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.025),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: Color(0xFFE6F4EC),
                        child: Icon(
                          Icons.shopping_cart_outlined,
                          color: verdeUnimed,
                        ),
                      ),

                      const SizedBox(width: 13),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'CARRINHOS REGISTRADOS',
                              style: TextStyle(
                                color: textoSecundario,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                                fontSize: 12,
                              ),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              '${_carrinhos.length}',
                              style: const TextStyle(
                                color: verdeUnimed,
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                TextField(
                  controller: _pesquisaController,
                  onChanged: (valor) {
                    setState(() {
                      _pesquisa = valor;
                    });
                  },
                  decoration: InputDecoration(
                    hintText:
                        'Pesquisar carrinho ou camareira...',

                    prefixIcon: const Icon(
                      Icons.search,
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
                            icon: const Icon(Icons.close),
                          )
                        : null,

                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(color: Color(0xFFE5ECE7)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(color: verdeUnimed, width: 1.5),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: _carregando
                ? const Center(
                    child: CircularProgressIndicator(
                      color: verdeUnimed,
                    ),
                  )
                : RefreshIndicator(
                    color: verdeUnimed,
                    onRefresh: _carregarCarrinhos,
                    child: filtrados.isEmpty
                        ? ListView(
                            physics:
                                const AlwaysScrollableScrollPhysics(),
                            children: [
                              const SizedBox(height: 75),

                              Icon(
                                Icons.inventory_2_outlined,
                                size: 62,
                                color: verdeUnimed.withValues(alpha: 0.35),
                              ),

                              const SizedBox(height: 15),

                              Center(
                                child: Text(
                                  _carrinhos.isEmpty
                                      ? 'Nenhum carrinho registrado.'
                                      : 'Nenhum resultado encontrado.',
                                  style: const TextStyle(
                                    color: Colors.black54,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            physics:
                                const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(
                              18,
                              8,
                              18,
                              25,
                            ),
                            itemCount: filtrados.length,
                            itemBuilder: (context, index) {
                              return _cartaoCarrinho(
                                filtrados[index],
                              );
                            },
                          ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ==========================================================
// FORMULÁRIO INDEPENDENTE DE EDIÇÃO
//
// Este widget possui seus próprios controladores e estado.
//
// Os controladores são descartados no dispose() deste widget,
// depois que o Flutter remove o formulário da árvore.
// ==========================================================

class _EditarCarrinhoSheet extends StatefulWidget {
  final CarrinhoEnxovaisModel carrinho;
  final CarrinhoEnxovaisService service;

  const _EditarCarrinhoSheet({
    required this.carrinho,
    required this.service,
  });

  @override
  State<_EditarCarrinhoSheet> createState() =>
      _EditarCarrinhoSheetState();
}

class _EditarCarrinhoSheetState
    extends State<_EditarCarrinhoSheet> {
  static const Color verdeUnimed = Color(0xFF00995D);
  static const Color fundo = Color(0xFFF3F7F5);
  static const Color textoPrincipal = Color(0xFF26332C);
  static const Color textoSecundario = Color(0xFF78847D);

  static const List<String> _enxovais = [
    'Camisola',
    'Pijama',
    'Short',
    'Traçado',
    'Impermeável',
    'Toalha Pediátrica',
    'Toalha Adulto',
    'Kit Higiene',
    'Manta',
    'Manta Pediátrica',
    'Cueiro',
    'Fronha Janequini',
  ];

  static const List<String> _tamanhos = [
    'P',
    'M',
    'G',
    'GG',
    '3G',
    '4G',
  ];

  late final TextEditingController _numeroController;
  late final TextEditingController _observacaoController;

  // Chave: Nome do item|Tamanho.
  // Exemplo: Camisola|P
  // Itens sem tamanho: Toalha Adulto|
  final Map<String, int> _quantidades = {};

  bool _salvando = false;

  @override
  void initState() {
    super.initState();

    // Inicializa os controladores dentro do próprio widget.
    _numeroController = TextEditingController(
      text: widget.carrinho.numeroCarrinho,
    );

    _observacaoController = TextEditingController(
      text: widget.carrinho.observacao ?? '',
    );

    // Recupera as quantidades que já estavam salvas.
    for (final item in widget.carrinho.itens) {
      final chave = '${item.nome}|${item.tamanho ?? ''}';

      _quantidades[chave] =
          (_quantidades[chave] ?? 0) + item.quantidade;
    }
  }

  @override
  void dispose() {
    // Os controladores são descartados somente quando
    // este formulário for removido da árvore de widgets.
    _numeroController.dispose();
    _observacaoController.dispose();

    super.dispose();
  }

  // ========================================================
  // VERIFICAR SE O ITEM POSSUI TAMANHO
  // ========================================================

  bool _temTamanho(String nome) {
    return const [
      'Camisola',
      'Pijama',
      'Short',
    ].contains(nome);
  }

  // ========================================================
  // CHAVE DA QUANTIDADE
  // ========================================================

  String _chave(String nome, [String tamanho = '']) {
    return '$nome|$tamanho';
  }

  // ========================================================
  // CONSULTAR QUANTIDADE
  // ========================================================

  int _quantidade(String nome, [String tamanho = '']) {
    return _quantidades[_chave(nome, tamanho)] ?? 0;
  }

  // ========================================================
  // ALTERAR QUANTIDADE
  // ========================================================

  void _alterarQuantidade(
    String nome,
    String tamanho,
    int diferenca,
  ) {
    if (_salvando) return;

    setState(() {
      final chave = _chave(nome, tamanho);

      final novoValor =
          (_quantidades[chave] ?? 0) + diferenca;

      if (novoValor <= 0) {
        _quantidades.remove(chave);
      } else {
        _quantidades[chave] = novoValor;
      }
    });
  }

  // ========================================================
  // CONTROLE DE QUANTIDADE
  // ========================================================

  Widget _controle(
    String nome, [
    String tamanho = '',
  ]) {
    final atual = _quantidade(nome, tamanho);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          visualDensity: VisualDensity.compact,
          onPressed: atual > 0 && !_salvando
              ? () {
                  _alterarQuantidade(
                    nome,
                    tamanho,
                    -1,
                  );
                }
              : null,
          icon: const Icon(
            Icons.remove_circle_outline,
          ),
          color: Colors.redAccent,
        ),

        SizedBox(
          width: 25,
          child: Text(
            '$atual',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        IconButton(
          visualDensity: VisualDensity.compact,
          onPressed: _salvando
              ? null
              : () {
                  _alterarQuantidade(
                    nome,
                    tamanho,
                    1,
                  );
                },
          icon: const Icon(
            Icons.add_circle_outline,
          ),
          color: verdeUnimed,
        ),
      ],
    );
  }

  // ========================================================
  // CARTÃO DE ITEM COM TAMANHO
  // ========================================================

  Widget _cartaoComTamanho(String nome) {
    final subtotal = _tamanhos.fold<int>(
      0,
      (soma, tamanho) {
        return soma + _quantidade(nome, tamanho);
      },
    );

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    nome,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                Text(
                  'Total: $subtotal',
                  style: const TextStyle(
                    color: verdeUnimed,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            Wrap(
              spacing: 5,
              runSpacing: 4,
              children: _tamanhos.map((tamanho) {
                return Container(
                  padding: const EdgeInsets.only(
                    left: 7,
                    right: 2,
                  ),
                  decoration: BoxDecoration(
                    color: fundo,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        tamanho,
                        style: const TextStyle(
                          color: verdeUnimed,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      _controle(nome, tamanho),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  // ========================================================
  // CARTÃO DE ITEM SEM TAMANHO
  // ========================================================

  Widget _cartaoSemTamanho(String nome) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 5,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                nome,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            _controle(nome),
          ],
        ),
      ),
    );
  }

  // ========================================================
  // TOTAL DE PEÇAS
  // ========================================================

  int get _totalPecas {
    return _quantidades.values.fold<int>(
      0,
      (soma, valor) => soma + valor,
    );
  }

  // ========================================================
  // SALVAR ALTERAÇÕES
  // ========================================================

  Future<void> _salvar() async {
    if (_salvando) return;

    final numero = _numeroController.text.trim();

    if (numero.isEmpty) {
      _mostrarMensagem(
        'Informe o número do carrinho.',
        erro: true,
      );
      return;
    }

    final itensAtualizados = <ItemCarrinhoEnxoval>[];

    for (final entrada in _quantidades.entries) {
      if (entrada.value <= 0) continue;

      final partes = entrada.key.split('|');

      itensAtualizados.add(
        ItemCarrinhoEnxoval(
          nome: partes[0],
          tamanho: partes.length > 1 && partes[1].isNotEmpty
              ? partes[1]
              : null,
          quantidade: entrada.value,
        ),
      );
    }

    if (itensAtualizados.isEmpty) {
      _mostrarMensagem(
        'Adicione pelo menos um enxoval.',
        erro: true,
      );
      return;
    }

    setState(() {
      _salvando = true;
    });

    try {
      final observacao =
          _observacaoController.text.trim();

      // Cria uma cópia do registro original.
      //
      // O ID, a camareira e a data de criação são preservados.
      final atualizado = widget.carrinho.copyWith(
        numeroCarrinho: numero,
        itens: itensAtualizados,
        observacao: observacao.isEmpty ? null : observacao,
        removerObservacao: observacao.isEmpty,
      );

      // Atualiza o registro existente no armazenamento local.
      await widget.service.atualizarCarrinho(atualizado);

      // Fecha o formulário informando que salvou corretamente.
      if (!mounted) return;

      Navigator.of(context).pop(true);
    } catch (erro) {
      if (!mounted) return;

      setState(() {
        _salvando = false;
      });

      _mostrarMensagem(
        'Erro ao atualizar carrinho: $erro',
        erro: true,
      );
    }
  }

  // ========================================================
  // MENSAGEM DO FORMULÁRIO
  // ========================================================

  void _mostrarMensagem(
    String mensagem, {
    bool erro = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor: erro ? Colors.red : verdeUnimed,
      ),
    );
  }

  // ========================================================
  // CONSTRUÇÃO DO FORMULÁRIO
  // ========================================================

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        height: MediaQuery.of(context).size.height * 0.92,
        decoration: const BoxDecoration(
          color: fundo,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(24),
          ),
        ),
        child: Column(
          children: [
            // CABEÇALHO
            Padding(
              padding: const EdgeInsets.fromLTRB(
                18,
                16,
                18,
                10,
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Editar carrinho',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF26332C),
                      ),
                    ),
                  ),

                  IconButton(
                    onPressed: _salvando
                        ? null
                        : () {
                            Navigator.of(context).pop(false);
                          },
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),

            // CONTEÚDO ROLÁVEL
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  16,
                  4,
                  16,
                  16,
                ),
                children: [
                  // NÚMERO DO CARRINHO
                  TextField(
                    controller: _numeroController,
                    enabled: !_salvando,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Número do carrinho',
                      prefixIcon: const Icon(
                        Icons.shopping_cart_outlined,
                        color: verdeUnimed,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  const Text(
                    'Quantidades dos enxovais',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // LISTA DE ENXOVAIS
                  ..._enxovais.map((nome) {
                    if (_temTamanho(nome)) {
                      return _cartaoComTamanho(nome);
                    }

                    return _cartaoSemTamanho(nome);
                  }),

                  const SizedBox(height: 10),

                  // OBSERVAÇÃO
                  TextField(
                    controller: _observacaoController,
                    enabled: !_salvando,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Observações (opcional)',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // TOTAL DE PEÇAS
                  Text(
                    'Total de peças: $_totalPecas',
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      color: verdeUnimed,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            // BOTÃO SALVAR
            Container(
              padding: const EdgeInsets.fromLTRB(
                16,
                12,
                16,
                16,
              ),
              color: Colors.white,
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _salvando ? null : _salvar,
                  icon: _salvando
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(
                    _salvando
                        ? 'SALVANDO...'
                        : 'SALVAR ALTERAÇÕES',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: verdeUnimed,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================================
// DIÁLOGO DE SENHA PARA EXCLUSÃO
//
// Widget separado para manter o estado do campo de senha
// independente da tela do histórico.
// ==========================================================

class _DialogoSenhaExclusao extends StatefulWidget {
  final String numeroCarrinho;
  final String senhaCorreta;

  const _DialogoSenhaExclusao({
    required this.numeroCarrinho,
    required this.senhaCorreta,
  });

  @override
  State<_DialogoSenhaExclusao> createState() =>
      _DialogoSenhaExclusaoState();
}

class _DialogoSenhaExclusaoState
    extends State<_DialogoSenhaExclusao> {
  final TextEditingController _senhaController =
      TextEditingController();

  bool _mostrarSenha = false;

  String? _erroSenha;

  @override
  void dispose() {
    _senhaController.dispose();
    super.dispose();
  }

  // ========================================================
  // VALIDAR SENHA
  // ========================================================

  void _validarSenha() {
    if (_senhaController.text == widget.senhaCorreta) {
      Navigator.of(context).pop(true);
      return;
    }

    setState(() {
      _erroSenha = 'Senha incorreta. Tente novamente.';
    });
  }

  // ========================================================
  // CONSTRUÇÃO DO DIÁLOGO
  // ========================================================

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 24,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),

      title: const Row(
        children: [
          Icon(
            Icons.lock_outline,
            color: Colors.orange,
          ),
          SizedBox(width: 9),
          Expanded(
            child: Text('Autorização necessária'),
          ),
        ],
      ),

      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Para excluir o carrinho '
            '${widget.numeroCarrinho}, informe a senha '
            'de administrador.',
          ),

          const SizedBox(height: 16),

          TextField(
            controller: _senhaController,
            obscureText: !_mostrarSenha,
            autofocus: false,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _validarSenha(),
            decoration: InputDecoration(
              labelText: 'Senha de administrador',
              prefixIcon: const Icon(Icons.key),
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() {
                    _mostrarSenha = !_mostrarSenha;
                  });
                },
                icon: Icon(
                  _mostrarSenha
                      ? Icons.visibility_off
                      : Icons.visibility,
                ),
              ),
              errorText: _erroSenha,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            'A exclusão é permanente e não poderá ser desfeita.',
            style: TextStyle(
              color: Colors.black54,
              fontSize: 12,
            ),
          ),
        ],
      ),

      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(false);
          },
          child: const Text('Cancelar'),
        ),

        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          onPressed: _validarSenha,
          child: const Text('Autorizar exclusão'),
        ),
      ],
    );
  }
}
