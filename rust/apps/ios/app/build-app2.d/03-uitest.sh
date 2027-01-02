# build-app2 分段 03-uitest：桥自检驱动族（编排入口 build-app2.sh
# 按序 source；与原单文件同序同文，切分账见
# docs/reports/refactor_build_scripts_20261203.md）。
# U1 批新文件（UI 自检驱动 / 标题字段 representable /
# 落点映射纯函数）：同拆分例，各自以 -primary-file
# 出一个 .o。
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeUITest.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/TitleTextField.swift" \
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
  $COMMON -o "$OUT/bridge_uitest.o"
# 桥 UITest 拆分文件（refactor_godfile_round2 桥核心道）：primary 一遍。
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
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeUITestFixture.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_uitest_fixture.o"
# 桥 UITest 拆分文件（refactor_godfile_round2 桥核心道）：primary 一遍。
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
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeUITestDriver.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_uitest_driver.o"
# 桥 UITest 拆分文件（refactor_godfile_round2 桥核心道）：primary 一遍。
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
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeUITestDriverRun.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_uitest_driverrun.o"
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/TitleTextField.swift" \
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
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITest.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_uitest_editor.o"
# 正文行内标签胶囊景（HT236）：primary 一遍。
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
  "$HERE/MomentInputLatency.swift" \
  "$HERE/MomentBridgeUITestEditor.swift" -primary-file "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/TitleTextField.swift" \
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
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" \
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
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITest.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_uitest_hashtag.o"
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
  "$HERE/MomentInputLatency.swift" \
  "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" -primary-file "$HERE/MomentBridgeUITestTapFocus.swift" \
  "$HERE/MomentBridgeUITestBgSheet.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/TitleTextField.swift" \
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
  "$HERE/MomentExportContext.swift" "$HERE/MomentExportFiles.swift" "$HERE/MomentExportStyles.swift" "$HERE/MomentExportChrome.swift" "$HERE/MomentExportInlines.swift" "$HERE/MomentExportBlocks.swift" "$HERE/MomentExportHtml.swift" "$HERE/MomentExportMarkdown.swift" "$HERE/MomentExportImageOptions.swift" "$HERE/MomentExportPanel.swift" "$HERE/MomentExportPdf.swift" "$HERE/MomentExportSharePreview.swift" "$HERE/MomentBridgeExportProbe.swift" \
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
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITest.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentBridgeExportProbeFixture.swift" "$HERE/MomentBridgeExportProbePdf.swift" "$HERE/MomentExportPdfDraw.swift" "$HERE/MomentExportPdfDrawBlocks.swift" "$HERE/MomentExportPdfDrawFlow.swift" "$HERE/MomentExportPdfDrawMedia.swift" "$HERE/MomentExportPdfDrawMd.swift" "$HERE/MomentBridgeExportProbeBg.swift" "$HERE/MomentBridgeExportProbeBand.swift" "$HERE/MomentBridgeExportProbePixel.swift" "$HERE/MomentBridgeExportProbeHeader.swift" "$HERE/MomentBridgeExportFailProbe.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_uitest_tapfocus.o"
# 桥 UITest 编辑器拆分文件（refactor_godfile_round2 尾批 F 道）：primary 一遍。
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
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeUITestTitle.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_uitest_title.o"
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeUITestMath.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/TitleTextField.swift" \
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
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITest.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_uitest_math.o"
# 桥 UITest 数学拆分文件（refactor_godfile_round2 尾批 F 道）：primary 一遍。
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
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_uitest_slash.o"
# 121 增补（fix_run_decor_carrier_20261205）：
# EnterSplit 独立一遍（DT46-6 首 primary 唯一性）。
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
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeUITestEnterSplit.swift" \
  "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_uitest_entersplit.o"
# MD 双态增补（fix_editor_md_dual_state_20261205）：
# MdDualState 独立一遍（DT46-6 首 primary 唯一性）。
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
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" \
  "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_uitest_mddualstate.o"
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
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMdDualState.swift" \
  "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_uitest_mddualstatecycles.o"
# 桥 UITest 数学拆分文件（refactor_godfile_round2 尾批 F 道）：primary 一遍。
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
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeUITestMathSteps.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_uitest_mathsteps.o"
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeUITestBlocks.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/TitleTextField.swift" \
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
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITest.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_uitest_blocks.o"
# 桥 UITest 块拆分文件（refactor_godfile_round2 尾批 F 道）：primary 一遍。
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
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeUITestUndoTail.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_uitest_undotail.o"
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeUITestImage.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/TitleTextField.swift" \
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
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITest.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_uitest_image.o"
# 桥 UITest 图片拆分文件（refactor_godfile_round2 桥核心道）：primary 一遍。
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
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeUITestGallery.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_uitest_gallery.o"
# 桥 UITest 图片拆分文件（refactor_godfile_round2 桥核心道）：primary 一遍。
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
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeUITestProbes.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_uitest_probes.o"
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeUITestHome.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/TitleTextField.swift" \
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
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITest.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_uitest_home.o"
# 桥 UITest 首页拆分文件（refactor_godfile_round2 尾批 F 道）：primary 一遍。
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
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeUITestHomeActions.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_uitest_homeactions.o"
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeUITestCover.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/TitleTextField.swift" \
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
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITest.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_uitest_cover.o"
# 桥 UITest 封面拆分文件（refactor_godfile_round2 尾批 F 道）：primary 一遍。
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
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeUITestCoverBucket.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_uitest_coverbucket.o"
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeUITestSettings.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/TitleTextField.swift" \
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
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITest.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_uitest_settings.o"
# 桥 UITest 设置拆分文件（refactor_godfile_round2 尾批 F 道）：primary 一遍。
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
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeUITestSettingsRoutes.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_uitest_settingsroutes.o"
# 桥 UITest 设置拆分文件（refactor_godfile_round2 尾批 F 道）：primary 一遍。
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
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeUITestTapMatrix.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_uitest_tapmatrix.o"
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeUITestChrome.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/TitleTextField.swift" \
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
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITest.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_uitest_chrome.o"
# 桥 UITest 铬拆分文件（refactor_godfile_round2 尾批 F 道）：primary 一遍。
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
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_uitest_bg.o"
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
  "$HERE/MomentEditorView.swift" "$HERE/MomentEditorUI.swift" "$HERE/MomentEditorScrollRestore.swift" \
  "$HERE/MomentEditorModel.swift" "$HERE/MomentEditorModelTrace.swift" \
  "$HERE/MomentLibrary.swift" "$HERE/MomentLibraryWatchdog.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestBg.swift" \
  "$HERE/MomentBridgeUITestTapFocus.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_uitest_bgsheet.o"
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeUITestMedia.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/TitleTextField.swift" \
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
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITest.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_uitest_media.o"
