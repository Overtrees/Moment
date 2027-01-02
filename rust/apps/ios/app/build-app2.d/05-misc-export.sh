# build-app2 分段 05-misc-export：桥恢复/权限/撤销/导出族（编排入口 build-app2.sh
# 按序 source；与原单文件同序同文，切分账见
# docs/reports/refactor_build_scripts_20261203.md）。
# 配对二维码批新文件（配对页 URL → 二维码图纯函
# 数）：同拆分例，以 -primary-file 出一个 .o；其
# 余 19 遍已把它作次级输入（跨文件符号可见）。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/bridge_qr.o"
# 快照恢复批新文件（M3 backup_restore_snapshot
# 工具本体 BridgeBackupTools）：同拆分例，以
# -primary-file 出一个 .o；其余各遍已把它作次
# 级输入（跨文件符号可见）。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/bridge_restore.o"
# SVG 光栅化批新文件（解码漏斗 SVG 内容嗅探分
# 流 / 离屏 WKWebView 光栅化）：同拆分例，以
# -primary-file 出一个 .o；其余 20 遍已把它作
# 次级输入（跨文件符号可见）。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/svg_raster.o"
# 权限中心批新文件（权限状态真读 / 请求分发 /
# 本地网络探针 / 权限页）：同拆分例，以
# -primary-file 出一个 .o；其余 21 遍已把它作
# 次级输入（跨文件符号可见）。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/permissions.o"
# 笔记锁定批新文件（feat/note-lock-ios）：同拆分例，
# 以 -primary-file 出一个 .o；其余各遍已把它作次级输入。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/notelock.o"
# 字体工厂批新文件（fix_dynamic_type_follow：类
# 别中枢 FontHub + 缩放工厂 FontFactory）：同拆
# 分例，以 -primary-file 出一个 .o；其余 22 遍
# 已把它作次级输入（跨文件符号可见）。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/font_factory.o"
# E2 撤销体系新文件（impl_editor_undo_e2：撤销
# 历史纯状态机 UndoHistoryCore）：同拆分例，以
# -primary-file 出一个 .o；其余各遍已把它作次级
# 输入（跨文件符号可见）。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/undo.o"
# P-08 跨栏落点纯核心新文件（impl_cross_column_drag_20261203：
# DragTargetCore 指针规则）：同拆分例，以 -primary-file 出一个 .o；
# 其余各遍已把它作次级输入（跨文件符号可见）。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentBridgeUITestDragCross.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentDragTarget.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/drag_target.o"
# P-08 跨栏拖拽桥景新文件（impl_cross_column_drag_20261203：
# drag_cross_column 场景）：同拆分例，以 -primary-file 出一个 .o；
# 其余各遍已把它作次级输入（跨文件符号可见）。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentDragTarget.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeUITestDragCross.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/uitest_drag_cross.o"
# 待删集决策核心新文件（fix_consecutive_delete_crash：PendingDeletionCore 纯状态机）：同拆分例，以
# -primary-file 出一个 .o；其余各遍已把它作次级
# 输入（跨文件符号可见）。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/pendingdeletion.o"
# 回收页新文件（feat_recycle_bin：RecycleBinView 设置二级页）：同拆分例，以
# -primary-file 出一个 .o；其余各遍已把它作次级
# 输入（跨文件符号可见）。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentRecycleBin.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/recyclebin.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/imageload.o"
# 图区点按单点拆分文件（fix_image_area_tap_
# matrix 立）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/imageface.o"
# 限高内滚面单点拆分文件（fix_bridge_
# calls_safearea 立）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/capped_scroll.o"
# 天气服务拆分文件（refactor_godfile_split
# 第一步立）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/weather.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeather.swift"  "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/weather_keys.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentWeatherLocation.swift" "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/weather_location.o"
# 文字大小行内展开拆分文件（feat_text_size
# 立）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/textsize.o"
# 导出族拆分文件（refactor_godfile_split
# B2 立）：primary 一遍。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/export_pdf.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentExportSharePreview.swift" "$HERE/MomentExportPdf.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/export_share_preview.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentExportContext.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/export_context.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" "$HERE/MomentExportContext.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentExportFiles.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/export_files.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentExportStyles.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/export_styles.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentExportChrome.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/export_chrome.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentExportInlines.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/export_inlines.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentExportBlocks.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/export_blocks.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentExportHtml.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/export_html.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/export_markdown.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentInputLatency.swift" \
  "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportPanel.swift" -primary-file "$HERE/MomentExportImageOptions.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/export_image_options.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentInputLatency.swift" \
  "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" -primary-file "$HERE/MomentExportPanel.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/export_panel.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeExportProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/bridge_export_probe.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeExportProbeFixture.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentEditorHashtag.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/bridge_export_probe_fixture.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeExportProbePdf.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentEditorHashtag.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/bridge_export_probe_pdf.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbePdf.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentEditorHashtag.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/bridge_export_probe_bg.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbePdf.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentEditorHashtag.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/bridge_export_probe_band.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbePdf.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentEditorHashtag.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/bridge_export_probe_pixel.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbePdf.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportFailProbe.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentEditorHashtag.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/bridge_export_probe_header.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbePdf.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeExportFailProbe.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentEditorHashtag.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/bridge_export_probe_fail.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentExportPdfDraw.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentEditorHashtag.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/export_pdf_draw.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentExportPdfDrawFlow.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentEditorHashtag.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/export_pdf_draw_flow.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentEditorHashtag.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/export_pdf_draw_blocks.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentEditorHashtag.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/export_pdf_draw_media.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentEditorHashtag.swift" \
"$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/export_pdf_draw_md.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  "$HERE/MomentContinuedProcessing.swift" \
  "$HERE/MomentLiveActivity.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  "$HERE/MomentBridgeQR.swift" \
  "$HERE/MomentSvgRaster.swift" \
  "$HERE/MomentFontFactory.swift" \
  "$HERE/MomentPermissions.swift" \
  "$HERE/MomentNoteLock.swift" \
  "$HERE/MomentUndo.swift" \
  "$HERE/MomentPendingDeletion.swift" \
  "$HERE/MomentRecycleBin.swift" \
  \
  \
  "$HERE/MomentSplashHost.swift" "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" \
  "$HERE/MomentImageLoad.swift" \
  "$HERE/MomentImageFace.swift" \
  "$HERE/MomentCappedScroll.swift" \
  "$HERE/MomentWeather.swift" "$HERE/MomentWeatherKeys.swift" "$HERE/MomentWeatherLocation.swift" \
  "$HERE/MomentTextSize.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentBridgeExportProbe.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" \
  -primary-file "$HERE/MomentInputLatency.swift" \
  "$HERE/MomentVideoViews.swift" \
  "$HERE/MomentImagePage.swift" \
  "$HERE/MomentDiag.swift" \
  "$HERE/MomentIOS27.swift" "$HERE/MomentSpotlight.swift" "$HERE/MomentSpotlightScene.swift" \
  "$HERE/MomentDiagCoverage.swift" \
  "$HERE/MomentDiagView.swift" \
  "$HERE/MomentMarks.swift" \
  "$HERE/MomentLang.swift" \
  "$HERE/MomentMediaDecode.swift" \
  "$HERE/MomentTokens.swift" "$HERE/MomentGlass.swift" \
  "$HERE/MomentMdFace.swift" "$HERE/MomentMdFaceTokens.swift" "$HERE/MomentAtomKind.swift" "$HERE/MomentDuoRail.swift" "$HERE/MomentSubpageLayout.swift" \
  "$HERE/MomentMdViews.swift" \
  "$HERE/MomentMathEngine.swift" \
  "$HERE/MomentMathSvgRaster.swift" \
  "$HERE/MomentMathStore.swift" \
  "$HERE/MomentSimMdFull.swift" \
  "$HERE/MomentBlockViews.swift" \
  "$HERE/MomentEditorText.swift" "$HERE/MomentEditorTextView.swift" "$HERE/MomentEditorTextViewTap.swift" "$HERE/MomentEditorHashtag.swift" \
  "$HERE/MomentSettings.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
  "$HERE/MomentBridgeScopeEditor.swift" \
  "$HERE/MomentBridgeToolSets.swift" \
  "$HERE/MomentEditorFindBar.swift" \
  "$HERE/MomentHomeGridView.swift" \
  "$HERE/MomentMultiSelectStore.swift" \
  "$HERE/MomentNoteAI.swift" \
  "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentEditorScrollState.swift" \
  "$HERE/MomentEditorHeaderActions.swift" \
  "$HERE/MomentHomeMultiSelectActions.swift" \
  "$HERE/MomentNoteLockFace.swift" \
  "$HERE/MomentEditorHotZone.swift" \
  "$HERE/MomentEditorSlashEstimate.swift" \
  "$HERE/MomentEditorRunEnter.swift" \
  "$HERE/MomentHomeGroup.swift" \
  "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/input_latency.o"
