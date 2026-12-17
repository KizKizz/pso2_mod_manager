import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:pso2_mod_manager/app_localization/app_text.dart';
import 'package:pso2_mod_manager/app_paths/main_paths.dart';
import 'package:pso2_mod_manager/global_vars.dart';
import 'package:pso2_mod_manager/shared_prefs.dart';
import 'package:pso2_mod_manager/v3_widgets/horizintal_divider.dart';

import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

Future<bool> repathFixConfirmPopup(context, isPso2bin, String curPath) async {
  TextEditingController previousPathText = TextEditingController();
  TextEditingController curPathText = TextEditingController();
  curPathText.text = curPath;
  bool isWorking = false;
  return await showDialog(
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
            contentPadding: EdgeInsets.only(top: 0, bottom: isWorking ? 10 : 0, left: 10, right: 10),
            content: isWorking
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      LoadingAnimationWidget.staggeredDotsWave(color: Theme.of(context).colorScheme.primary, size: 100),
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(appText.processing, style: Theme.of(context).textTheme.bodyLarge),
                      ),
                    ],
                  )
                : Column(
                    spacing: 5,
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isPso2bin)
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 5,
                          children: [
                            Text(appText.previousPso2binPath, style: Theme.of(context).textTheme.titleMedium),
                            SizedBox(
                              width: MediaQuery.of(context).size.width / 1.6,
                              child: TextField(
                                controller: previousPathText,
                                decoration: InputDecoration(labelText: appText.enterPath, border: OutlineInputBorder()),
                                maxLines: 1,
                                onChanged: (value) {
                                  setState(() {});
                                },
                              ),
                            ),
                          ],
                        ),
                      if (!isPso2bin)
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 5,
                          children: [
                            Text(appText.previousMainFolderPath, style: Theme.of(context).textTheme.titleMedium),
                            SizedBox(
                              width: MediaQuery.of(context).size.width / 1.6,
                              child: TextField(
                                controller: previousPathText,
                                decoration: InputDecoration(labelText: appText.enterPath, border: OutlineInputBorder()),
                                maxLines: 1,
                                onChanged: (value) {
                                  setState(() {});
                                },
                              ),
                            ),
                          ],
                        ),
                      HoriDivider(),
                      if (isPso2bin)
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 5,
                          children: [
                            Text(appText.currentPso2binPath, style: Theme.of(context).textTheme.titleMedium),
                            SizedBox(
                              width: MediaQuery.of(context).size.width / 1.6,
                              child: TextField(
                                controller: curPathText,
                                decoration: InputDecoration(labelText: appText.enterPath, border: OutlineInputBorder()),
                                maxLines: 1,
                                onChanged: (value) {
                                  setState(() {});
                                },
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
                                  curPathText.text = directoryPath;
                                }
                              },
                              child: Text(appText.browse),
                            ),
                          ],
                        ),
                      if (!isPso2bin)
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 5,
                          children: [
                            Text(appText.currentMainFolderPath, style: Theme.of(context).textTheme.titleMedium),
                            SizedBox(
                              width: MediaQuery.of(context).size.width / 1.6,
                              child: TextField(
                                controller: curPathText,
                                decoration: InputDecoration(labelText: appText.enterPath, border: OutlineInputBorder()),
                                maxLines: 1,
                                onChanged: (value) {
                                  setState(() {});
                                },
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
                                    curPathText.text = directoryPath;
                                  } else {
                                    curPathText.text = directoryPath.endsWith(p.separator) ? '${directoryPath}PSO2 Mod Manager' : '$directoryPath${p.separator}PSO2 Mod Manager';
                                  }
                                }
                              },
                              child: Text(appText.browse),
                            ),
                          ],
                        ),
                    ],
                  ),
            actionsPadding: const EdgeInsets.only(top: 0, bottom: 10, left: 10, right: 10),
            actions: isWorking
                ? null
                : [
                    const HoriDivider(),
                    OverflowBar(
                      spacing: 5,
                      overflowSpacing: 5,
                      children: [
                        OutlinedButton(
                          onPressed: previousPathText.text.isEmpty || curPathText.text.isEmpty || isWorking
                              ? null
                              : () async {
                                  isWorking = true;
                                  setState(() {});
                                  await Future.delayed(Duration(milliseconds: 1000));
                                  bool result = await jsonFilePathsReplace(previousPathText.text, curPathText.text);
                                  if (result && isPso2bin && pso2binDirPath != curPathText.text) {
                                    pso2binDirPath = curPathText.text;
                                    final prefs = await SharedPreferences.getInstance();
                                    modManCurActiveProfile == 1 ? prefs.setString('pso2binDirPath', pso2binDirPath) : prefs.setString('pso2binDirPath_profile2', pso2binDirPath);
                                  }
                                  if (result && !isPso2bin && mainDataDirPath != curPathText.text) {
                                    mainDataDirPath = curPathText.text;
                                    final prefs = await SharedPreferences.getInstance();
                                    prefs.setString('mainDataDirPath', mainDataDirPath);
                                  }
                                  // ignore: use_build_context_synchronously
                                  Navigator.of(context).pop(result ? true : false);
                                },
                          child: Text(appText.process),
                        ),
                        OutlinedButton(
                          onPressed: () {
                            Navigator.of(context).pop(false);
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
