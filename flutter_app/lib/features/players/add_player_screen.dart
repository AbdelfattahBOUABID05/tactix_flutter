import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/l10n/app_localizations.dart';
import 'package:flutter_application_1/models/player.dart';
import 'package:flutter_application_1/models/player_validation.dart';
import 'package:flutter_application_1/widgets/custom_button.dart';
import 'package:flutter_application_1/widgets/custom_input.dart';
import 'package:flutter_application_1/widgets/language_switch_button.dart';

class AddPlayerScreen extends StatefulWidget {
  const AddPlayerScreen({super.key, this.existingPlayers = const <Player>[]});

  final List<Player> existingPlayers;

  @override
  State<AddPlayerScreen> createState() => _AddPlayerScreenState();
}

class _AddPlayerScreenState extends State<AddPlayerScreen> {
  final _nameController = TextEditingController();
  final _numberController = TextEditingController();
  PlayerRole _position = PlayerRole.cm;
  String? _nameError;
  String? _numberError;

  void _save() {
    final nameError = PlayerValidation.nameError(_nameController.text);
    final numberError = PlayerValidation.jerseyNumberError(
      _numberController.text,
      existingPlayers: widget.existingPlayers,
    );
    setState(() {
      _nameError = nameError;
      _numberError = numberError;
    });
    if (nameError != null || numberError != null) return;

    final player = Player(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      jerseyNumber: int.parse(_numberController.text.trim()),
      position: _position,
    );
    Navigator.of(context).pop(player);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _numberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Player'.tr(context)),
        actions: const <Widget>[LanguageSwitchButton()],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomInput(
                    label: 'Name',
                    controller: _nameController,
                    errorText: _nameError,
                  ),
                  const SizedBox(height: 16),
                  CustomInput(
                    label: 'Jersey Number',
                    controller: _numberController,
                    keyboardType: TextInputType.number,
                    errorText: _numberError,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<PlayerRole>(
                    initialValue: _position,
                    decoration: InputDecoration(
                      labelText: 'Position'.tr(context),
                    ),
                    items: PlayerRole.values
                        .map(
                          (role) => DropdownMenuItem(
                            value: role,
                            child: Text(role.label.tr(context)),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (value) => setState(() => _position = value ?? PlayerRole.cm),
                  ),
                  const SizedBox(height: 20),
                  CustomButton(label: 'Save Player', onPressed: _save),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}