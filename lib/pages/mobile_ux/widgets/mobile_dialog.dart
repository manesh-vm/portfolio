import 'package:flutter/material.dart';

/// One button of a [showMobileDialog] card.
class MobileDialogAction<T> {
  const MobileDialogAction(this.label, this.value);

  final String label;
  final T value;
}

/// The phone's dialog: a soft rounded card at the bottom of the screen with a
/// row of text buttons, like One UI. Opens inside the phone's screen.
/// Returns the value of the tapped action, or null when dismissed.
Future<T?> showMobileDialog<T>(
  BuildContext context, {
  required String title,
  Widget? content,
  required List<MobileDialogAction<T>> actions,
}) {
  return showDialog<T>(
    context: context,
    useRootNavigator: false,
    barrierColor: Colors.black38,
    builder: (context) => Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
        child: Material(
          color: const Color(0xFFF4F2F3),
          elevation: 6,
          shape: ContinuousRectangleBorder(borderRadius: BorderRadius.circular(52)),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 22, 0, 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 26),
                  child: Text(
                    title,
                    style: const TextStyle(fontSize: 15, color: _ink, decoration: TextDecoration.none),
                  ),
                ),
                if (content != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(26, 8, 26, 0),
                    child: DefaultTextStyle.merge(
                      style: const TextStyle(color: _ink, decoration: TextDecoration.none),
                      child: content,
                    ),
                  ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
                  child: SizedBox(
                    height: 52,
                    child: Row(
                      children: [
                        for (var i = 0; i < actions.length; i++) ...[
                          if (i > 0)
                            const VerticalDivider(
                              width: 1,
                              thickness: 1,
                              indent: 14,
                              endIndent: 14,
                              color: Color(0x1F000000),
                            ),
                          Expanded(
                            child: InkWell(
                              onTap: () => Navigator.of(context).pop(actions[i].value),
                              borderRadius: BorderRadius.circular(26),
                              child: Center(
                                child: Text(
                                  actions[i].label,
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _ink),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

const _ink = Color(0xFF121212);
