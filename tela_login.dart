
import 'package:flutter/material.dart';

//TELA INICIAL DE ENTRADA DAS CAMAREIRAS

class TelaLogin extends StatefulWidget {
  final Function(String nomeCamareira) onLogin;

  const TelaLogin({
    super.key,
    required this.onLogin,
  });

  @override
  State<TelaLogin> createState() => _TelaLoginState();
}

class _TelaLoginState extends State<TelaLogin> {
  static const Color verde = Color(0xFF00995D);
  static const Color verdeEscuro = Color(0xFF007A49);
  static const Color fundo = Color(0xFFF3F7F5);
  static const Color texto = Color(0xFF26332C);

  final List<String> camareiras = [
    'Aline Ferreira',
    'Ana Paula',
    'Azenir Sanches',
    'Cristiane Centurion',
    'Lourdes Rezende',
    'Sandra Ojeda',
    'Vera Lucia',
    'Renata Maidana',
  ];

  String? camareiraSelecionada;
  bool carregando = false;

  void avancar() {
    if (camareiraSelecionada == null ||
        camareiraSelecionada!.trim().isEmpty) {
      mostrarMensagem('Selecione seu nome para continuar.');
      return;
    }

    setState(() {
      carregando = true;
    });

    widget.onLogin(camareiraSelecionada!);
  }

  void mostrarMensagem(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor: verdeEscuro,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fundo,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: Column(
                  children: [
                    // =========================================
                    // CABEÇALHO
                    // =========================================

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(
                        25, 45, 25, 55,
                      ),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            verde,
                            verdeEscuro,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(35),
                          bottomRight: Radius.circular(35),
                        ),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 90,
                            height: 90,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(
                                alpha: 0.17,
                              ),
                              borderRadius:
                                  BorderRadius.circular(26),
                              border: Border.all(
                                color: Colors.white.withValues(
                                  alpha: 0.3,
                                ),
                              ),
                            ),
                            child: const Icon(
                              Icons.local_hospital_rounded,
                              color: Colors.white,
                              size: 52,
                            ),
                          ),

                          const SizedBox(height: 22),

                          const Text(
                            'HOTELARIA UNIMED',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 25,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            'Gestão de Enxovais Hospitalares',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withValues(
                                alpha: 0.88,
                              ),
                              fontSize: 14,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // =========================================
                    // CARTÃO DE LOGIN
                    // =========================================

                    Transform.translate(
                      offset: const Offset(0, -25),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                        ),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(
                                  alpha: 0.07,
                                ),
                                blurRadius: 25,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              // TÍTULO

                              const Text(
                                'Bem-vinda!',
                                style: TextStyle(
                                  fontSize: 25,
                                  fontWeight: FontWeight.w800,
                                  color: texto,
                                ),
                              ),

                              const SizedBox(height: 9),

                              Text(
                                'Para começar, identifique-se '
                                'selecionando seu nome abaixo.',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade600,
                                  height: 1.5,
                                ),
                              ),

                              const SizedBox(height: 28),

                              // IDENTIFICAÇÃO

                              const Row(
                                children: [
                                  Icon(
                                    Icons.person_outline_rounded,
                                    color: verde,
                                    size: 20,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Identificação',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: texto,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 12),

                              DropdownButtonFormField<String>(
                                initialValue: camareiraSelecionada,
                                isExpanded: true,
                                hint: const Text(
                                  'Selecione seu nome',
                                ),
                                icon: const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: verde,
                                ),
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: fundo,
                                  contentPadding:
                                      const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 17,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.circular(15),
                                    borderSide: BorderSide.none,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.circular(15),
                                    borderSide: BorderSide(
                                      color: Colors.grey.shade200,
                                    ),
                                  ),
                                  focusedBorder:
                                      OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.circular(15),
                                    borderSide:
                                        const BorderSide(
                                      color: verde,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                                items: camareiras.map((nome) {
                                  return DropdownMenuItem<String>(
                                    value: nome,
                                    child: Text(
                                      nome,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: texto,
                                      ),
                                    ),
                                  );
                                }).toList(),
                                onChanged: carregando
                                    ? null
                                    : (valor) {
                                        setState(() {
                                          camareiraSelecionada =
                                              valor;
                                        });
                                      },
                              ),

                              const SizedBox(height: 28),

                              // BOTÃO ENTRAR

                              SizedBox(
                                width: double.infinity,
                                height: 56,
                                child: ElevatedButton(
                                  onPressed:
                                      carregando ? null : avancar,
                                  style:
                                      ElevatedButton.styleFrom(
                                    backgroundColor: verde,
                                    foregroundColor: Colors.white,
                                    disabledBackgroundColor:
                                        verde.withValues(
                                      alpha: 0.6,
                                    ),
                                    elevation: 0,
                                    shape:
                                        RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(15),
                                    ),
                                  ),
                                  child: carregando
                                      ? const SizedBox(
                                          width: 24,
                                          height: 24,
                                          child:
                                              CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2.5,
                                          ),
                                        )
                                      : const Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment
                                                  .center,
                                          children: [
                                            Text(
                                              'ACESSAR SISTEMA',
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight:
                                                    FontWeight.w800,
                                                letterSpacing: 0.7,
                                              ),
                                            ),
                                            SizedBox(width: 10),
                                            Icon(
                                              Icons.arrow_forward_rounded,
                                              size: 21,
                                            ),
                                          ],
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // =========================================
                    // RODAPÉ
                    // =========================================

                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        20, 0, 20, 25,
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.verified_user_outlined,
                            color: verde,
                            size: 23,
                          ),

                          const SizedBox(height: 8),

                          Text(
                            'Sistema de Controle de Enxovais',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 5),

                          Text(
                            'Hotelaria Hospitalar',
                            style: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
