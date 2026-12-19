
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const VPNApp());
}

const Color graphite = Color(0xFF111315);
const Color panel = Color(0xFF1C2022);
const Color neon = Color(0xFF39FF75);

class VPNApp extends StatelessWidget {
  const VPNApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ВПН',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: graphite,
        colorScheme: const ColorScheme.dark(
          primary: neon,
          surface: panel,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: graphite,
          elevation: 0,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool connected = false;
  bool loading = false;
  List<String> servers = [];
  int selectedServer = 0;

  @override
  void initState() {
    super.initState();
    loadServers();
  }

  Future<void> loadServers() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      servers = prefs.getStringList('servers') ?? [];
      selectedServer = prefs.getInt('selectedServer') ?? 0;
      if (selectedServer >= servers.length) selectedServer = 0;
    });
  }

  Future<void> saveServers() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('servers', servers);
    await prefs.setInt('selectedServer', selectedServer);
  }

  void addServer() {
    final controller = TextEditingController();
    final nameController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: panel,
        title: const Text('Добавить сервер'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                hintText: 'Название сервера',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Вставьте ссылку VLESS',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () async {
              final link = controller.text.trim();
              if (link.startsWith('vless://')) {
                final name = nameController.text.trim().isEmpty
                    ? 'Сервер ${servers.length + 1}'
                    : nameController.text.trim();
                setState(() {
                  servers.add('$name|$link');
                  selectedServer = servers.length - 1;
                });
                await saveServers();
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  void showServers() {
    showModalBottomSheet(
      context: context,
      backgroundColor: panel,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'МОИ СЕРВЕРЫ',
                style: TextStyle(
                  color: neon,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              if (servers.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('Пока нет добавленных серверов'),
                ),
              ...List.generate(servers.length, (index) {
                final parts = servers[index].split('|');
                final name = parts.first;
                return ListTile(
                  title: Text(name),
                  leading: Icon(
                    selectedServer == index
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: neon,
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      setState(() {
                        servers.removeAt(index);
                        if (selectedServer >= servers.length) {
                          selectedServer = 0;
                        }
                      });
                      await saveServers();
                      if (context.mounted) Navigator.pop(context);
                      showServers();
                    },
                  ),
                  onTap: () async {
                    setState(() => selectedServer = index);
                    await saveServers();
                    if (context.mounted) Navigator.pop(context);
                  },
                );
              }),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    addServer();
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Добавить сервер'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: neon,
                    foregroundColor: Colors.black,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'ВПН',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w900,
            letterSpacing: 3,
          ),
        ),
        actions: [
          IconButton(
            onPressed: showServers,
            icon: const Icon(Icons.dns_outlined, color: neon),
            tooltip: 'Мои серверы',
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              const Text(
                'ЗАЩИЩЁННОЕ СОЕДИНЕНИЕ',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 11,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 30),
              GestureDetector(
                onTap: () {
                  setState(() => connected = !connected);
                },
                child: Container(
                  width: 190,
                  height: 190,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: panel,
                    border: Border.all(
                      color: connected ? neon : Colors.white24,
                      width: 3,
                    ),
                    boxShadow: connected
                        ? [
                            BoxShadow(
                              color: neon.withValues(alpha: 0.25),
                              blurRadius: 35,
                              spreadRadius: 5,
                            ),
                          ]
                        : [],
                  ),
                  child: Icon(
                    Icons.power_settings_new,
                    size: 85,
                    color: connected ? neon : Colors.white54,
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Text(
                connected ? 'ВКЛЮЧЕНО' : 'ВЫКЛЮЧЕНО',
                style: TextStyle(
                  color: connected ? neon : Colors.white70,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 4,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                servers.isEmpty
                    ? 'Добавьте сервер VLESS'
                    : servers[selectedServer].split('|').first,
                style: const TextStyle(color: Colors.white54),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: panel,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.shield_outlined, color: neon),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        connected
                            ? 'Статус: включён (демо-режим)'
                            : 'Статус: ожидание подключения',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                    const Icon(Icons.circle, color: Colors.white24, size: 9),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: OutlinedButton.icon(
                  onPressed: showServers,
                  icon: const Icon(Icons.dns_outlined),
                  label: const Text('УПРАВЛЕНИЕ СЕРВЕРАМИ'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: neon,
                    side: const BorderSide(color: neon),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
