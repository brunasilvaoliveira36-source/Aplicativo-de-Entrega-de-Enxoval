
import 'package:flutter/material.dart';


// Tela inicial do aplicativo.
// FUNCIONALIDADES  QUE FORAM MANTIDAS:
// 1. Identifica a camareira ativa.
// 2. Acessa Nova Entrega.
// 3. Acessa Histórico de Entregas.
// 4. Acessa Carrinho de Enxovais.
// 5. Acessa Histórico de Carrinhos.
// 6. Permite trocar de camareira.

// Os registros são armazenados no Supabase.
// ==========================================================

class HomeScreen extends StatefulWidget {
  final String nomeCamareira;

  final VoidCallback onNovaEntrega;
  final VoidCallback onHistorico;
  final VoidCallback onSair;
  final VoidCallback onCarrinhoEnxovais;
  final VoidCallback onHistoricoCarrinhos;

  const HomeScreen({
    super.key,
    required this.nomeCamareira,
    required this.onNovaEntrega,
    required this.onHistorico,
    required this.onSair,
    required this.onCarrinhoEnxovais,
    required this.onHistoricoCarrinhos,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  // ========================================================
  // CORES INSTITUCIONAIS
  // ========================================================

  static const Color verdeUnimed = Color(0xFF00995D);
  static const Color verdeEscuro = Color(0xFF007A4B);
  static const Color fundo = Color(0xFFF3F7F5);
  static const Color textoPrincipal = Color(0xFF26332C);
  static const Color textoSecundario = Color(0xFF78847D);

  // ========================================================
  // CONFIRMAÇÃO DE TROCA DE CAMAREIRA
  // ========================================================

  Future<void> _confirmarSaida() async {

    final confirmar = await showDialog<bool>(
      context: context,

      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),

          title: const Row(
            children: [
              Icon(
                Icons.logout_rounded,
                color: Colors.redAccent,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Trocar camareira?',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: textoPrincipal,
                  ),
                ),
              ),
            ],
          ),

          content: Text(
            'Deseja sair do perfil de ${widget.nomeCamareira} '
            'para selecionar outra camareira?',
            style: const TextStyle(
              fontSize: 14,
              color: textoSecundario,
              height: 1.5,
            ),
          ),

          actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text(
                'Cancelar',
                style: TextStyle(
                  color: textoSecundario,
                ),
              ),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: verdeUnimed,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),

              onPressed: () {
                Navigator.pop(context, true);
              },

              child: const Text('Trocar'),
            ),
          ],
        );
      },
    );

    if (confirmar == true) {
      widget.onSair();
    }
  }

  // ========================================================
  // CARTÃO DE ACESSO
  // ========================================================

  Widget _cartaoAcesso({
    required String titulo,
    required String descricao,
    required IconData icone,
    required Color cor,
    required VoidCallback acao,
    String? etiqueta,
  }) {

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(19),

      child: InkWell(
        onTap: acao,
        borderRadius: BorderRadius.circular(19),

        child: Container(
          padding: const EdgeInsets.all(17),

          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(19),
            border: Border.all(
              color: const Color(0xFFE8EEEA),
            ),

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

              // ÍCONE
              Container(
                width: 54,
                height: 54,

                decoration: BoxDecoration(
                  color: cor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(16),
                ),

                child: Icon(
                  icone,
                  color: cor,
                  size: 27,
                ),
              ),

              const SizedBox(width: 15),

              // INFORMAÇÕES
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [

                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            titulo,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: textoPrincipal,
                            ),
                          ),
                        ),

                        if (etiqueta != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),

                            decoration: BoxDecoration(
                              color: cor.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(20),
                            ),

                            child: Text(
                              etiqueta,
                              style: TextStyle(
                                color: cor,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 5),

                    Text(
                      descricao,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: textoSecundario,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 15,
                color: Color(0xFFADB8B1),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ========================================================
  // TÍTULO DE SEÇÃO
  // ========================================================

  Widget _tituloSecao(String titulo, String subtitulo) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Text(
          titulo,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: textoPrincipal,
          ),
        ),

        const SizedBox(height: 4),

        Text(
          subtitulo,
          style: const TextStyle(
            fontSize: 12,
            color: textoSecundario,
          ),
        ),
      ],
    );
  }

  // ========================================================
  // CABEÇALHO
  // ========================================================

  Widget _cabecalho() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.fromLTRB(22, 20, 22, 26),

      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            verdeUnimed,
            verdeEscuro,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),

        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          // IDENTIFICAÇÃO DO APLICATIVO
          Row(
            children: [

              Container(
                width: 47,
                height: 47,

                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.17),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.20),
                  ),
                ),

                child: const Icon(
                  Icons.local_hospital_rounded,
                  color: Colors.white,
                  size: 27,
                ),
              ),

              const SizedBox(width: 12),

              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      'HOTELARIA UNIMED',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.4,
                      ),
                    ),

                    SizedBox(height: 3),

                    Text(
                      'Gestão de Enxovais Hospitalares',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),

              IconButton(
                tooltip: 'Trocar camareira',
                onPressed: _confirmarSaida,

                icon: const Icon(
                  Icons.logout_rounded,
                  color: Colors.white,
                ),
              ),
            ],
          ),

          const SizedBox(height: 27),

          // MENSAGEM DE BOAS-VINDAS
          const Text(
            'Bem-vinda!',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Acesse as ferramentas de gerenciamento '
            'de enxovais hospitalares.',
            style: TextStyle(
              fontSize: 13,
              color: Colors.white70,
              height: 1.4,
            ),
          ),

          const SizedBox(height: 20),

          // IDENTIFICAÇÃO DA CAMAREIRA
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),

            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.18),
              ),
            ),

            child: Row(
              children: [

                const CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.person_rounded,
                    color: verdeUnimed,
                    size: 23,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      const Text(
                        'CAMAREIRA ATIVA',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                          color: Colors.white70,
                        ),
                      ),

                      const SizedBox(height: 3),

                      Text(
                        widget.nomeCamareira,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),

                TextButton.icon(
                  onPressed: _confirmarSaida,

                  icon: const Icon(
                    Icons.swap_horiz_rounded,
                    size: 18,
                  ),

                  label: const Text(
                    'Trocar',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ========================================================
  // INDICADOR DO BANCO DE DADOS
  // ========================================================

  Widget _statusBancoDados() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),

      decoration: BoxDecoration(
        color: const Color(0xFFE9F6EF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: verdeUnimed.withValues(alpha: 0.12),
        ),
      ),

      child: Row(
        children: [

          Container(
            width: 43,
            height: 43,

            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
            ),

            child: const Icon(
              Icons.cloud_done_rounded,
              color: verdeUnimed,
              size: 24,
            ),
          ),

          const SizedBox(width: 13),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  'Armazenamento online',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: verdeEscuro,
                  ),
                ),

                SizedBox(height: 4),

                Text(
                  'Os registros são enviados para o banco '
                  'de dados online e podem ser consultados '
                  'em outros dispositivos.',
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.4,
                    color: Color(0xFF587363),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ========================================================
  // CONSTRUÇÃO DA TELA
  // ========================================================

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: fundo,

      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [

              // CABEÇALHO
              _cabecalho(),

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 25, 20, 20),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [

                    // TÍTULO
                    _tituloSecao(
                      'Painel de Controle',
                      'Escolha uma opção para continuar.',
                    ),

                    const SizedBox(height: 19),

                    // GERENCIAMENTO
                    _cartaoAcesso(
                      titulo: 'Nova entrega',
                      descricao:
                          'Registrar entrada ou saída de enxovais.',
                      icone: Icons.add_box_rounded,
                      cor: verdeUnimed,
                      acao: widget.onNovaEntrega,
                      etiqueta: 'PRINCIPAL',
                    ),

                    const SizedBox(height: 12),

                    _cartaoAcesso(
                      titulo: 'Histórico de entregas',
                      descricao:
                          'Consultar as entregas já registradas.',
                      icone: Icons.receipt_long_rounded,
                      cor: Colors.blue,
                      acao: widget.onHistorico,
                    ),

                    const SizedBox(height: 25),

                    // CARRINHOS
                    _tituloSecao(
                      'Controle de Carrinhos',
                      'Gerencie os carrinhos e suas movimentações.',
                    ),

                    const SizedBox(height: 19),

                    _cartaoAcesso(
                      titulo: 'Carrinho de Enxovais',
                      descricao:
                          'Registrar enxovais e quantidades '
                          'colocadas no carrinho.',
                      icone: Icons.shopping_cart_rounded,
                      cor: Colors.teal,
                      acao: widget.onCarrinhoEnxovais,
                      etiqueta: 'REGISTRO',
                    ),

                    const SizedBox(height: 12),

                    _cartaoAcesso(
                      titulo: 'Histórico de Carrinhos',
                      descricao:
                          'Consultar os carrinhos já registrados.',
                      icone: Icons.history_rounded,
                      cor: Colors.deepPurple,
                      acao: widget.onHistoricoCarrinhos,
                    ),

                    const SizedBox(height: 25),

                    // STATUS DO BANCO
                    _statusBancoDados(),

                    const SizedBox(height: 25),

                    // RODAPÉ
                    const Center(
                      child: Column(
                        children: [
                          Text(
                            'HOTELARIA UNIMED',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.1,
                              color: textoSecundario,
                            ),
                          ),

                          SizedBox(height: 5),

                          Text(
                            'Gestão de Enxovais Hospitalares',
                            style: TextStyle(
                              fontSize: 10,
                              color: textoSecundario,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
