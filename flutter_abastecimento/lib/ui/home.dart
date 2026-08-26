import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import '../root/pallet.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<dynamic> abastecimentos = [];

  @override
  void initState() {
    super.initState();
    carregarDados();
  }

  Future<void> carregarDados() async {
    final prefs = await SharedPreferences.getInstance();
    String? dados = prefs.getString('abastecimentos');

    if (dados != null) {
      setState(() {
        abastecimentos = json.decode(dados);
      });
    }
  }

  Future<void> salvarDados() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'abastecimentos',
      json.encode(abastecimentos),
    );
  }

  double calcularPrecoMedio() {
    if (abastecimentos.isEmpty) return 0;

    double valorTotal = 0;
    double litrosTotal = 0;

    for (var item in abastecimentos) {
      valorTotal += item['valor_pago'];
      litrosTotal += item['litros'];
    }

    if (litrosTotal == 0) return 0;

    return valorTotal / litrosTotal;
  }

  double calcularConsumoMedio() {
    if (abastecimentos.length < 2) return 0;

    double total = 0;
    int quantidade = 0;

    for (int i = 1; i < abastecimentos.length; i++) {
      double kmAtual = abastecimentos[i]['quilometragem'];
      double kmAnterior = abastecimentos[i - 1]['quilometragem'];
      double litros = abastecimentos[i]['litros'];

      double distancia = kmAtual - kmAnterior;

      if (distancia > 0 && litros > 0) {
        total += distancia / litros;
        quantidade++;
      }
    }

    if (quantidade == 0) return 0;

    return total / quantidade;
  }

  void excluir(int index) {
    setState(() {
      abastecimentos.removeAt(index);
    });

    salvarDados();
  }

  void abrirModal({int? index}) {
    bool editando = index != null;

    var item = editando ? abastecimentos[index] : null;

    TextEditingController data = TextEditingController(
      text: editando ? item['data'] : '',
    );

    TextEditingController combustivel = TextEditingController(
      text: editando ? item['combustivel'] : '',
    );

    TextEditingController litros = TextEditingController(
      text: editando ? item['litros'].toString() : '',
    );

    TextEditingController valor = TextEditingController(
      text: editando ? item['valor_pago'].toString() : '',
    );

    TextEditingController km = TextEditingController(
      text: editando ? item['quilometragem'].toString() : '',
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            editando
                ? 'Editar abastecimento'
                : 'Novo abastecimento',
          ),

          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 10,
              children: [
                TextField(
                  controller: data,
                  decoration: const InputDecoration(
                    labelText: 'Data',
                  ),
                ),

                TextField(
                  controller: combustivel,
                  decoration: const InputDecoration(
                    labelText: 'Combustível',
                  ),
                ),

                TextField(
                  controller: litros,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Litros',
                  ),
                ),

                TextField(
                  controller: valor,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Valor pago',
                  ),
                ),

                TextField(
                  controller: km,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Quilometragem',
                  ),
                ),
              ],
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancelar'),
            ),

            ElevatedButton(
              onPressed: () {
                if (data.text.isEmpty ||
                    combustivel.text.isEmpty ||
                    litros.text.isEmpty ||
                    valor.text.isEmpty ||
                    km.text.isEmpty) {
                  return;
                }

                Map<String, dynamic> novo = {
                  'data': data.text,
                  'combustivel': combustivel.text,
                  'litros': double.parse(
                    litros.text.replaceAll(',', '.'),
                  ),
                  'valor_pago': double.parse(
                    valor.text.replaceAll(',', '.'),
                  ),
                  'quilometragem': double.parse(
                    km.text.replaceAll(',', '.'),
                  ),
                };

                setState(() {
                  if (editando) {
                    abastecimentos[index] = novo;
                  } else {
                    abastecimentos.add(novo);
                  }
                });

                salvarDados();

                Navigator.pop(context);
              },
              child: Text(
                editando ? 'Alterar' : 'Salvar',
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back,
          ),
        ),

        title: const Text(
          'Abastecimentos',
        ),

        actions: [
          IconButton(
            onPressed: () {
              abrirModal();
            },
            icon: const Icon(
              Icons.add_circle,
              size: 36,
            ),
          ),
        ],
      ),

      body: Column(
        children: [
          Expanded(
            child: abastecimentos.isEmpty
                ? const Center(
                    child: Text(
                      'Nenhum abastecimento cadastrado',
                    ),
                  )
                : ListView.builder(
                    itemCount: abastecimentos.length,
                    itemBuilder: (context, index) {
                      var item = abastecimentos[index];

                      return InkWell(
                        onTap: () {
                          abrirModal(index: index);
                        },

                        child: Container(
                          height: 80,

                          decoration: const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: Colors.grey,
                                width: 0.5,
                              ),
                            ),
                          ),

                          child: Row(
                            children: [
                              const SizedBox(width: 20),

                              Expanded(
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.center,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item['combustivel'],
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),

                                    const SizedBox(height: 4),

                                    Text(
                                      '${item['data']} - '
                                      '${item['litros']} L',
                                    ),
                                  ],
                                ),
                              ),

                              IconButton(
                                onPressed: () {
                                  excluir(index);
                                },

                                icon: const Icon(
                                  Icons.close,
                                  size: 32,
                                  color: AppColors.p4,
                                ),
                              ),

                              const SizedBox(width: 10),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),

            decoration: BoxDecoration(
              color: AppColors.p1,
              border: const Border(
                top: BorderSide(
                  color: Colors.grey,
                  width: 0.5,
                ),
              ),
            ),

            child: Column(
              children: [
                Text(
                  'Preço médio: R\$ ${calcularPrecoMedio().toStringAsFixed(2).replaceAll('.', ',')} / L',
                ),

                const SizedBox(height: 5),

                Text(
                  'Consumo médio: ${calcularConsumoMedio().toStringAsFixed(1).replaceAll('.', ',')} km/L',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}