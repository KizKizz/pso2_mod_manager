// ignore_for_file: use_build_context_synchronously

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:pso2_mod_manager/app_localization/app_text.dart';
import 'package:pso2_mod_manager/global_vars.dart';
import 'package:pso2_mod_manager/item_swap/mod_swap_acc_functions.dart';
import 'package:pso2_mod_manager/item_swap/mod_swap_emote_functions.dart';
import 'package:pso2_mod_manager/item_swap/mod_swap_general_functions.dart';
import 'package:pso2_mod_manager/item_swap/mod_swap_helper_functions.dart';
import 'package:pso2_mod_manager/mod_add/item_data_class.dart';
import 'package:pso2_mod_manager/mod_add/mod_add_popup.dart';
import 'package:pso2_mod_manager/mod_data/mod_class.dart';
import 'package:pso2_mod_manager/mod_data/sub_mod_class.dart';
import 'package:pso2_mod_manager/shared_prefs.dart';
import 'package:pso2_mod_manager/v3_widgets/card_overlay.dart';
import 'package:pso2_mod_manager/v3_widgets/generic_item_icon_box.dart';
import 'package:pso2_mod_manager/v3_widgets/horizintal_divider.dart';
import 'package:signals/signals_flutter.dart';
import 'package:super_sliver_list/super_sliver_list.dart';
import 'package:url_launcher/url_launcher_string.dart';

Signal<String> itemSwapWorkingStatus = Signal('');

Future<void> itemSwapWorkingPopup(context, bool isVanillaSwap, ItemData lItemData, ItemData rItemData, Mod mod, SubMod submod, ItemCrossSwap itemCrossSwap) async {
  Directory swapOutputDir = Directory('');

  await showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return StatefulBuilder(
        builder: (context, setState) => SignalBuilder(
          builder: (context) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                side: BorderSide(color: Theme.of(context).colorScheme.outline, width: 1.5),
                borderRadius: const BorderRadius.all(Radius.circular(5)),
              ),
              backgroundColor: Theme.of(context).scaffoldBackgroundColor.withAlpha(uiDialogBackgroundColorAlpha.value),
              insetPadding: const EdgeInsets.all(0),
              titlePadding: EdgeInsets.zero,
              // title: const SizedBox(height: 25, child: AppTitleBar()),
              contentPadding: const EdgeInsets.only(top: 10, bottom: 0, left: 10, right: 10),
              content: Column(
                spacing: 5,
                mainAxisSize: MainAxisSize.min,
                children: [
                  OverflowBar(
                    spacing: 5,
                    overflowSpacing: 5,
                    overflowAlignment: OverflowBarAlignment.center,
                    children: [
                      CardOverlay(
                        paddingValue: 10,
                        child: Column(
                          spacing: 5,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GenericItemIconBox(iconImagePaths: [lItemData.iconImagePath], boxSize: const Size(100, 100), isNetwork: true),
                            Text(appText.categoryName(lItemData.category), style: Theme.of(context).textTheme.titleMedium),
                            Text(lItemData.getName(), style: Theme.of(context).textTheme.titleLarge),
                            ScrollbarTheme(
                              data: ScrollbarThemeData(trackVisibility: WidgetStatePropertyAll(scrollbarsAlwaysVisible.value), thumbVisibility: WidgetStatePropertyAll(scrollbarsAlwaysVisible.value)),
                              child: SingleChildScrollView(
                                physics: const SuperRangeMaintainingScrollPhysics(),
                                child: Padding(
                                  padding: EdgeInsets.only(right: scrollbarsAlwaysVisible.value ? 15 : 0),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: lItemData.getDetails().map((e) => Text(e)).toList(),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(5),
                        child: LoadingAnimationWidget.twoRotatingArc(color: Theme.of(context).colorScheme.primary, size: 30),
                      ),
                      CardOverlay(
                        paddingValue: 10,
                        child: Column(
                          spacing: 5,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GenericItemIconBox(iconImagePaths: [rItemData.iconImagePath], boxSize: const Size(100, 100), isNetwork: true),
                            Text(appText.categoryName(rItemData.category), style: Theme.of(context).textTheme.titleMedium),
                            Text(rItemData.getName(), style: Theme.of(context).textTheme.titleLarge),
                            ScrollbarTheme(
                              data: ScrollbarThemeData(trackVisibility: WidgetStatePropertyAll(scrollbarsAlwaysVisible.value), thumbVisibility: WidgetStatePropertyAll(scrollbarsAlwaysVisible.value)),
                              child: SingleChildScrollView(
                                physics: const SuperRangeMaintainingScrollPhysics(),
                                child: Padding(
                                  padding: EdgeInsets.only(right: scrollbarsAlwaysVisible.value ? 15 : 0),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: rItemData.getDetails().map((e) => Text(e)).toList(),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Icon(Icons.arrow_downward_rounded, size: 30),
                  CardOverlay(
                    paddingValue: 10,
                    child: Column(
                      spacing: 5,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GenericItemIconBox(iconImagePaths: [lItemData.iconImagePath], boxSize: const Size(100, 100), isNetwork: true),
                        Text(appText.categoryName(rItemData.category), style: Theme.of(context).textTheme.titleMedium),
                        Text(rItemData.getName(), style: Theme.of(context).textTheme.titleLarge),
                        Visibility(
                          visible: !isVanillaSwap,
                          child: Text(submod.submodName, style: Theme.of(context).textTheme.labelLarge),
                        ),
                        // SingleChildScrollView(
                        //   physics: const SuperRangeMaintainingScrollPhysics(),
                        //   child: Column(
                        //     mainAxisAlignment: MainAxisAlignment.start,
                        //     crossAxisAlignment: CrossAxisAlignment.start,
                        //     mainAxisSize: MainAxisSize.min,
                        //     children: rItemData.getDetails().map((e) => Text(e)).toList(),
                        //   ),
                        // )
                      ],
                    ),
                  ),
                ],
              ),
              actionsPadding: const EdgeInsets.only(top: 0, bottom: 10, left: 10, right: 10),
              actions: [
                const HoriDivider(),
                Row(
                  spacing: 5,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(itemSwapWorkingStatus.value),
                    OverflowBar(
                      spacing: 5,
                      overflowSpacing: 5,
                      children: [
                        Visibility(
                          visible: swapOutputDir.existsSync(),
                          child: OutlinedButton(
                            onPressed: () async {
                              launchUrlString(swapOutputDir.parent.path);
                            },
                            child: Text(appText.openInFileExplorer),
                          ),
                        ),
                        Visibility(
                          visible: swapOutputDir.existsSync(),
                          child: OutlinedButton(
                            onPressed: () async {
                              await modAddPopup(context, [swapOutputDir.path]);
                              // modAddDragDropPaths.add(swapOutputDir.path);
                              // mainSideMenuController.changePage(-1);
                              // footerSideMenuController.changePage(0);
                              // homepageCurrentWidget.value = const ModAdd();
                              // itemSwapWorkingStatus.value = '';
                              // curModAddDragDropStatus.value = ModAddDragDropState.fileInList;
                              // Navigator.of(context).pop();
                              // if (!isVanillaSwap) {
                              //   Navigator.of(context).pop();
                              //   Navigator.of(context).pop();
                              // }
                            },
                            child: Text(appText.addToModManager),
                          ),
                        ),
                        Visibility(
                          visible: !swapOutputDir.existsSync(),
                          child: OutlinedButton(
                            onPressed: itemSwapWorkingStatus.value.isEmpty
                                ? () async {
                                    swapOutputDir = Directory('');
                                    // Clean and create temp dirs
                                    await modSwapTempDirsRemove();
                                    await modSwapTempDirsCreate();
                                    if (isVanillaSwap) {
                                      if (selectedDisplayItemSwapCategory.value == defaultCategoryDirs[0]) {
                                        swapOutputDir = await modSwapAccessories(
                                          context,
                                          isVanillaSwap,
                                          mod,
                                          submod,
                                          lItemData.getIceDetails(),
                                          rItemData.getIceDetails(),
                                          rItemData.getName(),
                                          rItemData.getItemID(),
                                          lItemData.iconImagePath,
                                        );
                                      } else if (selectedDisplayItemSwapCategory.value == defaultCategoryDirs[14] || selectedDisplayItemSwapCategory.value == defaultCategoryDirs[7]) {
                                        swapOutputDir = await modSwapEmotes(
                                          context,
                                          isVanillaSwap,
                                          mod,
                                          submod,
                                          rItemData.getName(),
                                          lItemData.getIceDetails(),
                                          rItemData.getIceDetails(),
                                          itemCrossSwap,
                                        );
                                      } else {
                                        swapOutputDir = await modSwapGeneral(
                                          context,
                                          isVanillaSwap,
                                          mod,
                                          submod,
                                          lItemData.getIceDetails(),
                                          rItemData.getIceDetails(),
                                          rItemData.getName(),
                                          lItemData.getItemID(),
                                          rItemData.getItemID(),
                                          itemCrossSwap,
                                          lItemData.iconImagePath,
                                        );
                                      }
                                    } else {
                                      if (submod.category == defaultCategoryDirs[0]) {
                                        swapOutputDir = await modSwapAccessories(
                                          context,
                                          isVanillaSwap,
                                          mod,
                                          submod,
                                          lItemData.getIceDetails(),
                                          rItemData.getIceDetails(),
                                          rItemData.getName(),
                                          rItemData.getItemID(),
                                          lItemData.iconImagePath,
                                        );
                                      } else if (submod.category == defaultCategoryDirs[14] || submod.category == defaultCategoryDirs[7]) {
                                        swapOutputDir = await modSwapEmotes(
                                          context,
                                          isVanillaSwap,
                                          mod,
                                          submod,
                                          rItemData.getName(),
                                          lItemData.getIceDetails(),
                                          rItemData.getIceDetails(),
                                          itemCrossSwap,
                                        );
                                      } else {
                                        swapOutputDir = await modSwapGeneral(
                                          context,
                                          isVanillaSwap,
                                          mod,
                                          submod,
                                          lItemData.getIceDetails(),
                                          rItemData.getIceDetails(),
                                          rItemData.getName(),
                                          lItemData.getItemID(),
                                          rItemData.getItemID(),
                                          itemCrossSwap,
                                          lItemData.iconImagePath,
                                        );
                                      }
                                    }
                                  }
                                : null,
                            child: Text(appText.swap),
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () {
                            itemSwapWorkingStatus.value = '';
                            Navigator.of(context).pop();
                          },
                          child: Text(appText.returns),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      );
    },
  );
}
