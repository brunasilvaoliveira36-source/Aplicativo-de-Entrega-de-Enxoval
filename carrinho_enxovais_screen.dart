import 'package:flutter/material.dart';

import '../models/carrinho_enxovais_model.dart';
import '../services/carrinho_enxovais_service.dart';


// Módulo: Carrinho de Enxovais
// ==========================================================

class CarrinhoEnxovaisScreen extends StatefulWidget {
  final String nomeCamareira;

  const CarrinhoEnxovaisScreen({
    super.key,
    required this.nomeCamareira,
  });

  @override
  State<CarrinhoEnxovaisScreen> createState() =>
      _CarrinhoEnxovaisScreenState();
}

class _CarrinhoEnxovaisScreenState
    extends State<CarrinhoEnxovaisScreen> {
  static const Color verdeUnimed = Color(0xFF00995D);
  static const Color fundo = Color(0xFFF4F7F5);
  static const Color textoEscuro = Color(0xFF26332C);

  final CarrinhoEnxovaisService _service = CarrinhoEnxovaisService();

  final TextEditingController _numeroCarrinhoController =
      TextEditingController();

  final TextEditingController _observacaoController =
      TextEditingController();

  bool _salvando = false;

  final List<String> _tamanhos = [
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

  final List<String> _enxovaisComTamanho = [
    'Camisola',
    'Pijama',
    'Short',
  ];

  final List<String> _enxovais = [
    'Camisola',
    'Pijama',
    'Short',
    'Traçado',
    'Impermeável',
    'Toalha Ped',
    'Toalha',
    'Travesseiro',
    'Kit Higiene',
    'Manta',
    'Manta Ped',
    'Lençol liso',
    'Lençol Ped',
    'Lençol de elástico',
    'Cueiro',
    'Fronha',
    'Fronha de posicionador',
    'Faixa de contenção',
    'Salete',
    'Sabonete',
  ];

  final Map<String, int> _quantidades = {};

  String _chave(String item, [String tamanho = '']) {
    return '$item|$tamanho';
  }

  int _quantidade(String item, [String tamanho = '']) {
    return _quantidades[_chave(item, tamanho)] ?? 0;
  }

  void _adicionar(String item, [String tamanho = '']) {
    setState(() {
      final chave = _chave(item, tamanho);
      _quantidades[chave] = (_quantidades[chave] ?? 0) + 1;
    });
  }

  void _remover(String item, [String tamanho = '']) {
    setState(() {
      final chave = _chave(item, tamanho);
      final atual = _quantidades[chave] ?? 0;

      if (atual > 1) {
        _quantidades[chave] = atual - 1;
      } else {
        _quantidades.remove(chave);
      }
    });
  }

  int get _totalItens {
    return _quantidades.values.fold(
      0,
      (total, quantidade) => total + quantidade,
    );
  }

  int get _totalTipos {
    return _quantidades.entries
        .where((entrada) => entrada.value > 0)
        .map((entrada) => entrada.key.split('|').first)
        .toSet()
        .length;
  }

  Widget _controleQuantidade(
    String item, {
    String tamanho = '',
  }) {
    final quantidade = _quantidade(item, tamanho);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _botaoQuantidade(
          icone: Icons.remove,
          cor: quantidade > 0 ? Colors.redAccent : Colors.grey.shade400,
          habilitado: quantidade > 0,
          aoPressionar: () => _remover(item, tamanho),
        ),
        SizedBox(
          width: 25,
          child: Text(
            '$quantidade',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: textoEscuro,
            ),
          ),
        ),
        _botaoQuantidade(
          icone: Icons.add,
          cor: verdeUnimed,
          habilitado: true,
          aoPressionar: () => _adicionar(item, tamanho),
        ),
      ],
    );
  }

  Widget _botaoQuantidade({
    required IconData icone,
    required Color cor,
    required bool habilitado,
    required VoidCallback aoPressionar,
  }) {
    return Material(
      color: habilitado
          ? cor.withValues(alpha: 0.10)
          : Colors.grey.shade100,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: habilitado ? aoPressionar : null,
        borderRadius: BorderRadius.circular(9),
        child: SizedBox(
          width: 38,
          height: 38,
          child: Icon(
            icone,
            size: 20,
            color: cor,
          ),
        ),
      ),
    );
  }

  Widget _construirControleTamanho(
    String item,
    String tamanho,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 7,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),
      child: Row(
        children: [
          Container(
            constraints: const BoxConstraints(
              minWidth: 80,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 8,
            ),
            alignment: Alignment.centerLeft,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              tamanho,
              style: const TextStyle(
                color: verdeUnimed,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: _controleQuantidade(
              item,
              tamanho: tamanho,
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirItemComTamanhos(String item) {
    final total = _tamanhos.fold<int>(
      0,
      (soma, tamanho) => soma + _quantidade(item, tamanho),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: total > 0 ? verdeUnimed : Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 37,
                height: 37,
                decoration: BoxDecoration(
                  color: verdeUnimed.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.checkroom_outlined,
                  color: verdeUnimed,
                  size: 21,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: textoEscuro,
                  ),
                ),
              ),
              Text(
                'Total: $total',
                style: const TextStyle(
                  color: verdeUnimed,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(
            'Selecione as quantidades por tamanho',
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 9),
          LayoutBuilder(
            builder: (context, constraints) {
              const espacamento = 8.0;
              final largura = constraints.maxWidth;

              return Wrap(
                spacing: espacamento,
                runSpacing: 8,
                children: _tamanhos.map((tamanho) {
                  return SizedBox(
                    width: largura,
                    child: _construirControleTamanho(
                      item,
                      tamanho,
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _construirItemSimples(String item) {
    final quantidade = _quantidade(item);

    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: quantidade > 0 ? verdeUnimed : Colors.grey.shade200,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 37,
            height: 37,
            decoration: BoxDecoration(
              color: verdeUnimed.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              color: verdeUnimed,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              item,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: textoEscuro,
              ),
            ),
          ),
          _controleQuantidade(item),
        ],
      ),
    );
  }

  Widget _construirItem(String item) {
    if (_enxovaisComTamanho.contains(item)) {
      return _construirItemComTamanhos(item);
    }

    return _construirItemSimples(item);
  }

  List<ItemCarrinhoEnxoval> _gerarListaItens() {
    final List<ItemCarrinhoEnxoval> itens = [];

    for (final entrada in _quantidades.entries) {
      if (entrada.value <= 0) continue;

      final partes = entrada.key.split('|');
      final nome = partes[0];
      final tamanho = partes.length > 1 ? partes[1] : '';

      itens.add(
        ItemCarrinhoEnxoval(
          nome: nome,
          quantidade: entrada.value,
          tamanho: tamanho.isEmpty ? null : tamanho,
        ),
      );
    }

    return itens;
  }

  Future<void> _salvarCarrinho() async {
    if (_salvando) return;

    final numero = _numeroCarrinhoController.text.trim();

    if (numero.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Informe o número do carrinho.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final itens = _gerarListaItens();

    if (itens.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Adicione pelo menos um enxoval.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _salvando = true;
    });

    try {
      final carrinho = CarrinhoEnxovaisModel(
        numeroCarrinho: numero,
        camareira: widget.nomeCamareira,
        itens: itens,
        observacao: _observacaoController.text.trim().isEmpty
            ? null
            : _observacaoController.text.trim(),
      );

      final resultado = await _service.salvarCarrinho(carrinho);

      if (!mounted) return;

      setState(() {
        _salvando = false;
      });

      await _mostrarConfirmacao(resultado, numero);
    } catch (erro) {
      if (!mounted) return;

      setState(() {
        _salvando = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao salvar carrinho: $erro'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _mostrarConfirmacao(
    StatusSalvamentoCarrinho resultado,
    String numeroCarrinho,
  ) async {
    final salvoLocalmente =
        resultado == StatusSalvamentoCarrinho.salvoLocalmente;

    final iniciarNovo = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              icon: Icon(
                salvoLocalmente ? Icons.check_circle : Icons.error,
                size: 55,
                color: salvoLocalmente ? verdeUnimed : Colors.red,
              ),
              title: Text(
                salvoLocalmente ? 'Carrinho salvo!' : 'Atenção',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Text(
                salvoLocalmente
                    ? 'Carrinho nº $numeroCarrinho salvo no dispositivo com sucesso.\n\nDeseja iniciar outro carrinho?'
                    : 'Não foi possível confirmar o salvamento do carrinho.\n\nTente novamente.',
                textAlign: TextAlign.center,
              ),
              actionsAlignment: MainAxisAlignment.center,
              actions: [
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
                      Navigator.pop(dialogContext, true);
                    },
                    child: const Text(
                      'SIM, INICIAR NOVO CARRINHO',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: verdeUnimed,
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(dialogContext, false);
                    },
                    child: const Text(
                      'NÃO, VOLTAR',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ) ??
        false;

    if (!mounted) return;

    if (iniciarNovo) {
      _limparCarrinho();
    } else {
      Navigator.pop(context);
    }
  }

  void _limparCarrinho() {
    setState(() {
      _numeroCarrinhoController.clear();
      _observacaoController.clear();
      _quantidades.clear();
    });
  }

  @override
  void dispose() {
    _numeroCarrinhoController.dispose();
    _observacaoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fundo,
      appBar: AppBar(
        backgroundColor: verdeUnimed,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 4,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Carrinho de Enxovais',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            SizedBox(height: 2),
            Text(
              'Controle de peças e quantidades',
              style: TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(14, 13, 14, 0),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    verdeUnimed.withValues(alpha: 0.10),
                    Colors.white,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: verdeUnimed.withValues(alpha: 0.13)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: verdeUnimed,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.shopping_cart_checkout_rounded,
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
                          'Registro de enxovais',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: textoEscuro,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Responsável: ${widget.nomeCamareira}',
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.verified_rounded, color: verdeUnimed),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 21,
                        decoration: BoxDecoration(
                          color: verdeUnimed,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                      const SizedBox(width: 9),
                      const Text(
                        'Identificação do carrinho',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: textoEscuro,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _numeroCarrinhoController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: 'Informe o número do carrinho',
                      prefixIcon: const Icon(
                        Icons.shopping_cart_outlined,
                        color: verdeUnimed,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 15,
                        horizontal: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(13),
                        borderSide: BorderSide(
                          color: Colors.grey.shade200,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(13),
                        borderSide: BorderSide(
                          color: Colors.grey.shade200,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(13),
                        borderSide: const BorderSide(
                          color: verdeUnimed,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 22,
                        decoration: BoxDecoration(
                          color: verdeUnimed,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                      const SizedBox(width: 9),
                      const Text(
                        'Selecione os enxovais',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: textoEscuro,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Informe a quantidade de cada peça. Para camisola, pijama e short, selecione também o tamanho.',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 15),
                  ..._enxovais.map(_construirItem),
                  const SizedBox(height: 8),
                  const Text(
                    'Observações',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: textoEscuro,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _observacaoController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Observação (opcional)',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(13),
                        borderSide: BorderSide(
                          color: Colors.grey.shade200,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(13),
                        borderSide: BorderSide(
                          color: Colors.grey.shade200,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(13),
                        borderSide: const BorderSide(
                          color: verdeUnimed,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(
                18,
                14,
                18,
                16,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(22),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 10,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Tipos de enxoval selecionados',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '$_totalTipos',
                        style: const TextStyle(
                          color: verdeUnimed,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Quantidade total de peças',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '$_totalItens',
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: verdeUnimed,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _salvando ? null : _salvarCarrinho,
                      icon: _salvando
                          ? const SizedBox(
                              height: 19,
                              width: 19,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.save_outlined),
                      label: Text(
                        _salvando ? 'SALVANDO...' : 'SALVAR CARRINHO',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: verdeUnimed,
                        foregroundColor: Colors.white,
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                        textStyle: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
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
}