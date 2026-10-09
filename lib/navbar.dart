import 'package:car_manager/pages/Backup/BackupPage.dart';
import 'package:car_manager/pages/Legal/LegalPage.dart';
import 'package:car_manager/providers/car_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:workmanager/workmanager.dart';

class ResponsiveNavBarPage extends StatelessWidget {
  ResponsiveNavBarPage({
    super.key,
    required this.body,
    required this.currentIndex,
    required this.onNavigate
  });

  final Widget body;
  final int currentIndex;
  final ValueChanged<int> onNavigate;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  static const List<String> _menuItems = ['Mes voitures', 'Nouvelle dépense', 'Statistiques'];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final bool isLargeScreen = width > 800;

    return Theme(
      data: ThemeData.dark(),
      child: Scaffold(
        key: _scaffoldKey,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          titleSpacing: 0,
          leading: isLargeScreen
              ? null
              : IconButton(
                  icon: const Icon(Icons.menu),
                  onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                ),
          title: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _menuItems[currentIndex],
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (isLargeScreen) Expanded(child: _navBarItems()),
              ],
            ),
          ),
          actions: const [
            Padding(
              padding: EdgeInsets.only(right: 16.0),
              child: CircleAvatar(child: _ProfileIcon()),
            ),
          ],
        ),
        drawer: isLargeScreen ? null : _drawer(),
        body: body,
      ),
    );
  }

  Widget _drawer() => Drawer(
    child: ListView(
      children: List.generate(_menuItems.length, (i) =>
        ListTile(
          onTap: () {
            _scaffoldKey.currentState?.openEndDrawer(); // todo fix animation non faite
            onNavigate(i);
          },
          title: Text(_menuItems[i]),
        ),
      ),
    ),
  );

  Widget _navBarItems() => Row(
    mainAxisAlignment: MainAxisAlignment.end,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: List.generate(_menuItems.length, (i) =>
          InkWell(
            onTap: () => onNavigate(i),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 24.0,
                horizontal: 16,
              ),
              child: Text(_menuItems[i], style: const TextStyle(fontSize: 18)),
            ),
          ),
        )
        .toList(),
  );
}

enum Menu { itemOne, itemTwo, itemThree, itemFour, itemFive, itemSix, itemSeven }

class _ProfileIcon extends StatelessWidget {
  const _ProfileIcon();

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<Menu>(
      icon: const Icon(Icons.person),
      offset: const Offset(0, 40),
      onSelected: (Menu item) {},
      itemBuilder: (BuildContext context) => <PopupMenuEntry<Menu>>[
        const PopupMenuItem<Menu>(value: Menu.itemOne, child: Text('Compte')),
        const PopupMenuItem<Menu>(value: Menu.itemTwo, child: Text('Paramètres')),
        PopupMenuItem<Menu>(
          value: Menu.itemThree,
          child: const Text('Exporter les données'),
          onTap: () {
            context.read<CarProvider>().exportData();
          }
        ),
        PopupMenuItem<Menu>(
          value: Menu.itemSix,
          onTap: () {
            // la page se pose sur le navigateur racine (par-dessus la barre de navigation), avec le même thème sombre
            Navigator.of(context, rootNavigator: true).push(MaterialPageRoute(
              builder: (_) => Theme(data: ThemeData.dark(), child: const BackupPage()),
            ));
          },
          child: const Text('Sauvegarde et restauration'),
        ),
        PopupMenuItem<Menu>(
          value: Menu.itemSeven,
          onTap: () {
            Navigator.of(context, rootNavigator: true).push(MaterialPageRoute(
              builder: (_) => Theme(data: ThemeData.dark(), child: const LegalPage()),
            ));
          },
          child: const Text('Informations légales'),
        ),
        PopupMenuItem<Menu>(
          value: Menu.itemFour,
          onTap: () async {
            final messenger = ScaffoldMessenger.of(context);
            final provider = context.read<CarProvider>();
            try {
              final result = await provider.importData();
              if (result == null) return; // choix du fichier annulé
              final skipped = result.skippedAttachments > 0 ? ' (${result.skippedAttachments} ignorée(s))' : '';
              messenger.showSnackBar(SnackBar(content: Text(
                'Import terminé : ${result.cars} voiture(s), ${result.transactions} transaction(s), '
                '${result.attachments} pièce(s) jointe(s)$skipped',
              )));
            } catch (e) {
              messenger.showSnackBar(const SnackBar(content: Text('Import impossible : fichier invalide ou corrompu')));
            }
          },
          child: const Text('Importer des données'),
        ),
        if (kDebugMode)
          PopupMenuItem<Menu>(
            value: Menu.itemFive,
            onTap: () {
              context.read<CarProvider>().addDebugCar();
            },
            child: const Text('Générer une voiture de test'),
          ),
          PopupMenuItem<Menu>(
            value: Menu.itemFive,
            onTap: () {
              // sauvegarde forcée dans la tâche de fond (isolate sans écran), pour tester la connexion Google silencieuse
              Workmanager().registerOneOffTask("fr.psalame.car_manager.autoBackupNowOneOff", "autoBackupNow", initialDelay: const Duration(seconds: 5), existingWorkPolicy: ExistingWorkPolicy.replace);
            },
            child: const Text('Tester la sauvegarde (arrière-plan)'),
          ),
          PopupMenuItem<Menu>(
            value: Menu.itemFive,
            onTap: () {
              Workmanager().registerOneOffTask("fr.psalame.car_manager.checkRemindersOneOff", "checkReminders", initialDelay: const Duration(seconds: 5));
            },
            child: const Text('Rafraîchir les notifications'),
          ),
          
      ],
    );
  }
}
