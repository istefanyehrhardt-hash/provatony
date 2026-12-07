import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Buscador CEP',
      theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
      home: const ConsultaCepPage(),
    );
  }
}

class ConsultaCepPage extends StatefulWidget {
  const ConsultaCepPage({super.key});

  @override
  State<ConsultaCepPage> createState() => _ConsultaCepPageState();
}

class _ConsultaCepPageState extends State<ConsultaCepPage> {
  final _cepController = TextEditingController();
  final _logradouroController = TextEditingController();
  final _bairroController = TextEditingController();
  final _localidadeController = TextEditingController();
  final _ufController = TextEditingController();

  bool _carregando = false;

  @override
  void dispose() {
    _cepController.dispose();
    _logradouroController.dispose();
    _bairroController.dispose();
    _localidadeController.dispose();
    _ufController.dispose();
    super.dispose();
  }

  void _limparCampos() {
    _logradouroController.clear();
    _bairroController.clear();
    _localidadeController.clear();
    _ufController.clear();
  }

  void _mostrarMensagem(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _consultarCep() async {
    final cep = _cepController.text.replaceAll(RegExp(r'\D'), '');

    if (cep.length != 8) {
      _mostrarMensagem('Digite um CEP com 8 números.');
      return;
    }

    setState(() => _carregando = true);
    _limparCampos();

    try {
      final resposta =
          await http.get(Uri.parse('https://viacep.com.br/ws/$cep/json/'));

      if (resposta.statusCode != 200) {
        _mostrarMensagem('Erro ao consultar o CEP (${resposta.statusCode}).');
        return;
      }

      final dados = jsonDecode(resposta.body) as Map<String, dynamic>;

      if (dados['erro'] == true || dados['erro'] == 'true') {
        _mostrarMensagem('CEP não encontrado.');
        return;
      }

      _logradouroController.text = dados['logradouro'] ?? '';
      _bairroController.text = dados['bairro'] ?? '';
      _localidadeController.text = dados['localidade'] ?? '';
      _ufController.text = dados['uf'] ?? '';
    } catch (e) {
      _mostrarMensagem('Falha na conexão. Verifique sua internet.');
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  Widget _campo(String rotulo, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        readOnly: true,
        decoration: InputDecoration(
          labelText: rotulo,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buscador de CEP')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _cepController,
              keyboardType: TextInputType.number,
              maxLength: 9,
              decoration: const InputDecoration(
                labelText: 'CEP',
                hintText: 'Ex: 79400000',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => _consultarCep(),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _carregando ? null : _consultarCep,
                child: _carregando
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Consultar'),
              ),
            ),
            const SizedBox(height: 24),
            _campo('Logradouro', _logradouroController),
            _campo('Bairro', _bairroController),
            _campo('Localidade', _localidadeController),
            _campo('UF', _ufController),
          ],
        ),
      ),
    );
  }
}
