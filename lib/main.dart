import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tarefas',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.tealAccent),
      ),
      home: const MyHomePage(title: 'Tarefas'),
    );
  }
}

class Tarefa {
  String nome;
  bool concluida;

  Tarefa({required this.nome, this.concluida = false});

  Map<String, dynamic> toJson() => {'nome': nome, 'concluida': concluida};

  // Converte Mapa -> Tarefa (para ler)
  factory Tarefa.fromJson(Map<String, dynamic> json) => 
      Tarefa(nome: json['nome'], concluida: json['concluida']);
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final novaTarefaController = TextEditingController();
  List tarefas = [];

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  void adicionaTarefa(){
    if(novaTarefaController.text.isNotEmpty){
      setState(() {
        tarefas.add(Tarefa(nome:novaTarefaController.text));
        novaTarefaController.clear();
      });
      _salvarDados();
    }
  }

  Future<void> _salvarDados() async {
    final prefs = await SharedPreferences.getInstance();
    final String dadosCodificados = json.encode(
      tarefas.map((t) => t.toJson()).toList(),
    );
    await prefs.setString('lista_tarefas', dadosCodificados);
  }

  Future<void> _carregarDados() async {
    final prefs = await SharedPreferences.getInstance();
    final String? dadosSalvos = prefs.getString('lista_tarefas');

    if (dadosSalvos != null) {
      final List<dynamic> listaDecodificada = json.decode(dadosSalvos);
      setState(() {
        tarefas = listaDecodificada.map((item) => Tarefa.fromJson(item)).toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: novaTarefaController,
                    decoration: const InputDecoration(hintText: "Nova tarefa"),
                  ),
                ),
                IconButton(
                    onPressed: adicionaTarefa, 
                    icon: const Icon(Icons.add)
                )
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: tarefas.length,
                itemBuilder: (context, index) {
                  final item = tarefas[index];
                  
                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    child: CheckboxListTile(
                      value: item.concluida,
                      title: Text(
                        item.nome,
                        style: TextStyle(
                          decoration: item.concluida 
                              ? TextDecoration.lineThrough 
                              : TextDecoration.none,
                          color: item.concluida ? Colors.grey : Colors.black87,
                        ),
                      ),
                      
                      onChanged: (bool? valor) {
                        setState(() {
                          item.concluida = valor ?? false;
                        });
                        _salvarDados();
                      },
                      
                      secondary: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () {
                          setState(() {
                            tarefas.removeAt(index);
                          });
                        },
                      ),
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}