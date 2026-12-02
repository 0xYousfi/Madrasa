import 'dart:math';

import 'package:flutter/material.dart';

import '../models/profiles.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Ouvre la porte parentale. Renvoie true si un adulte l'a passée.
/// 1. Une multiplication, différente à chaque fois (un jeune enfant ne peut pas la deviner).
/// 2. Le code parent à 4 chiffres ; s'il n'existe pas encore, le parent le choisit.
Future<bool> openParentGate(BuildContext context) async {
  final ok = await Navigator.of(context).push<bool>(
    MaterialPageRoute(builder: (_) => const ParentGateScreen()),
  );
  return ok ?? false;
}

enum _Stage { question, code, newCode, confirmCode }

class ParentGateScreen extends StatefulWidget {
  const ParentGateScreen({super.key});

  @override
  State<ParentGateScreen> createState() => _ParentGateScreenState();
}

class _ParentGateScreenState extends State<ParentGateScreen> {
  final _rnd = Random();
  late int _a;
  late int _b;
  _Stage _stage = _Stage.question;
  String _typed = '';
  String _firstCode = '';
  String? _error;

  @override
  void initState() {
    super.initState();
    _newQuestion();
  }

  void _newQuestion() {
    _a = 3 + _rnd.nextInt(7);
    _b = 3 + _rnd.nextInt(7);
  }

  int get _length => _stage == _Stage.question ? '${_a * _b}'.length : 4;

  String get _title => switch (_stage) {
        _Stage.question => 'Combien font $_a × $_b ?',
        _Stage.code => 'Votre code parent',
        _Stage.newCode => 'Choisissez un code à 4 chiffres',
        _Stage.confirmCode => 'Tapez-le une deuxième fois',
      };

  void _tap(String digit) {
    if (_typed.length >= _length) return;
    setState(() {
      _error = null;
      _typed += digit;
    });
    if (_typed.length == _length) _check();
  }

  void _erase() {
    if (_typed.isEmpty) return;
    setState(() => _typed = _typed.substring(0, _typed.length - 1));
  }

  void _check() {
    final v = _typed;
    var passed = false;
    setState(() {
      _typed = '';
      switch (_stage) {
        case _Stage.question:
          if (v == '${_a * _b}') {
            _stage = profileStore.hasParentCode ? _Stage.code : _Stage.newCode;
          } else {
            _error = 'Ce n\'est pas la bonne réponse. Voici une autre question.';
            _newQuestion();
          }
        case _Stage.code:
          if (profileStore.checkCode(v)) {
            passed = true;
          } else {
            _error = 'Ce n\'est pas le bon code.';
          }
        case _Stage.newCode:
          _firstCode = v;
          _stage = _Stage.confirmCode;
        case _Stage.confirmCode:
          if (v == _firstCode) {
            profileStore.setParentCode(v);
            passed = true;
          } else {
            _error = 'Les deux codes ne sont pas pareils. Recommencez.';
            _stage = _Stage.newCode;
          }
      }
    });
    if (passed) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.sunBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: RoundBackButton(label: 'Fermer', borderColor: AppColors.sunLine),
              ),
              const SizedBox(height: 12),
              const Icon(Icons.lock_rounded, size: 52, color: AppColors.sun),
              const SizedBox(height: 8),
              Text('Pour les parents', style: titleStyle(28, color: AppColors.sunText)),
              const SizedBox(height: 10),
              Text(_title,
                  textAlign: TextAlign.center, style: bodyStyle(18, color: AppColors.sunText)),
              const SizedBox(height: 16),
              Semantics(
                label: '${_typed.length} chiffres tapés sur $_length',
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < _length; i++)
                      Container(
                        width: 52,
                        height: 60,
                        margin: const EdgeInsets.symmetric(horizontal: 5),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: i == _typed.length ? AppColors.sun : AppColors.sunLine,
                              width: i == _typed.length ? 3 : 2),
                        ),
                        child: Text(
                          i < _typed.length
                              ? (_stage == _Stage.question ? _typed[i] : '●')
                              : '',
                          style: titleStyle(26, color: AppColors.sunText),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(
                height: 44,
                child: Center(
                  child: Text(_error ?? '',
                      textAlign: TextAlign.center, style: bodyStyle(14, color: AppColors.sunInk)),
                ),
              ),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 320),
                    child: GridView.count(
                      shrinkWrap: true,
                      crossAxisCount: 3,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.5,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        for (final d in ['1', '2', '3', '4', '5', '6', '7', '8', '9'])
                          _Key(label: d, onTap: () => _tap(d)),
                        const SizedBox.shrink(),
                        _Key(label: '0', onTap: () => _tap('0')),
                        _Key(icon: Icons.backspace_outlined, label: 'Effacer', onTap: _erase),
                      ],
                    ),
                  ),
                ),
              ),
              Text(
                'Une question différente à chaque fois : un jeune enfant ne peut pas la deviner.',
                textAlign: TextAlign.center,
                style: bodyStyle(13, color: AppColors.sunInk),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({required this.label, required this.onTap, this.icon});

  final String label;
  final IconData? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: icon == null ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Center(
            child: icon != null
                ? Icon(icon, color: AppColors.sunInk, size: 28)
                : ExcludeSemantics(child: Text(label, style: titleStyle(26, color: AppColors.sunText))),
          ),
        ),
      ),
    );
  }
}
