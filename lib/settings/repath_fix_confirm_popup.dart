import 'package:file_selector/file_selector.dart' as FilePicker;
import 'package:flutter/material.dart';
import 'package:pso2_mod_manager/app_localization/app_text.dart';
import 'package:pso2_mod_manager/app_paths/main_paths.dart';
import 'package:pso2_mod_manager/global_vars.dart';
import 'package:pso2_mod_manager/shared_prefs.dart';
import 'package:pso2_mod_manager/v3_widgets/horizintal_divider.dart';

import 'package:path/path.dart' as p;

Future<void> repathFixConfirmPopup(context, isPso2bin, String curPath) async {
  TextEditingController previousPath = TextEditingController();
  await showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return StatefulBuilder(
        builder: (dialogContext, setState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              side: BorderSide(color: Theme.of(context).colorScheme.outline),
              borderRadius: const BorderRadius.all(Radius.circular(5)),
            ),
            backgroundColor: Theme.of(context).scaffoldBackgroundColor.withAlpha(uiDialogBackgroundColorAlpha.value),
            insetPadding: const EdgeInsets.all(5),
            titlePadding: const EdgeInsets.only(top: 5),
            title: Column(
              children: [
                Text(appText.pathFix, style: TextStyle(color: Theme.of(context).colorScheme.primary)),
                const HoriDivider(),
              ],
            ),
            contentPadding: const EdgeInsets.only(top: 0, bottom: 0, left: 10, right: 10),
            content: Column(
              spacing: 5,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isPso2bin)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    spacing: 10,
                    children: [
                      SizedBox(
                        width: 250,
                        child: TextField(
                          controller: previousPath,
                          decoration: InputDecoration(labelText: appText.pso2binDirPath),
                          maxLines: 1,
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          String? directoryPath;
                          if (useAltFilePicker) {
                            directoryPath = await FilePicker.getDirectoryPath();
                          } else {
                            directoryPath = await FilePicker.getDirectoryPath();
                          }
                          if (directoryPath != null && (p.basename(directoryPath) == 'pso2_bin' || p.basename(directoryPath) == 'Content')) {
                            previousPath.text = directoryPath;
                          }
                        },
                        child: Text(appText.browse),
                      ),
                    ],
                  ),
                if (!isPso2bin)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    spacing: 10,
                    children: [
                      SizedBox(
                        width: 250,
                        child: TextField(
                          controller: previousPath,
                          decoration: InputDecoration(labelText: appText.mainDirPath),
                          maxLines: 1,
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          String? directoryPath;
                          if (useAltFilePicker) {
                            directoryPath = await FilePicker.getDirectoryPath();
                          } else {
                            directoryPath = await FilePicker.getDirectoryPath();
                          }

                          if (directoryPath != null) {
                            if (p.basename(directoryPath) == 'PSO2 Mod Manager') {
                              previousPath.text = directoryPath;
                            } else {
                              previousPath.text = directoryPath.endsWith(p.separator) ? '${directoryPath}PSO2 Mod Manager' : '$directoryPath${p.separator}PSO2 Mod Manager';
                            }
                          }
                        },
                        child: Text(appText.browse),
                      ),
                    ],
                  ),
                Text(appText.dText(appText.currentPathLocation, curPath)),
              ],
            ),
            actionsPadding: const EdgeInsets.only(top: 0, bottom: 10, left: 10, right: 10),
            actions: [
              const HoriDivider(),
              OverflowBar(
                spacing: 5,
                overflowSpacing: 5,
                children: [
                  OutlinedButton(
                    onPressed: () async {
                      await jsonFilePathsReplace(previousPath.text, curPath);
                      // ignore: use_build_context_synchronously
                      Navigator.of(context).pop();
                    },
                    child: Text(appText.process),
                  ),
                  OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: Text(appText.returns),
                  ),
                ],
              ),
            ],
          );
        },
      );
    },
  );
}
