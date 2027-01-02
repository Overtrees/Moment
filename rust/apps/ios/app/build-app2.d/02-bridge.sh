# build-app2 分段 02-bridge：桥核心与工具族（编排入口 build-app2.sh
# 按序 source；与原单文件同序同文，切分账见
# docs/reports/refactor_build_scripts_20261203.md）。
# MCP 桥六文件（M1，plan_app_mcp_bridge.md §9.2）：
# 同拆分例，各自以 -primary-file 出一个 .o。
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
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
  $COMMON -o "$OUT/bridge_protocol.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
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
  $COMMON -o "$OUT/bridge_transport.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridge.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentBridgeTools.swift" \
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
  $COMMON -o "$OUT/bridge.o"
# 桥拆分文件（refactor_godfile_round2 尾批 F 道）：primary 一遍。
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
  -primary-file "$HERE/MomentBridgePairing.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_pairing.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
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
  $COMMON -o "$OUT/bridge_tools.o"
# 桥工具拆分文件（refactor_godfile_round2 媒体+桥工具道）：primary 一遍。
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
  -primary-file "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_readtools.o"
# 桥工具拆分文件（refactor_godfile_round2 媒体+桥工具道）：primary 一遍。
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
  -primary-file "$HERE/MomentBridgeWriteSupport.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_writesupport.o"
# 桥工具拆分文件（refactor_godfile_round2 媒体+桥工具道）：primary 一遍。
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
  -primary-file "$HERE/MomentBridgeEditorTools.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_editortools.o"
# 桥工具拆分文件（refactor_godfile_round2 媒体+桥工具道）：primary 一遍。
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
  -primary-file "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_writetools.o"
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
  -primary-file "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_crypto.o"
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
  -primary-file "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_bodytools.o"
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
  -primary-file "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_batch.o"
# 插件宿主拆分文件（阶段四）：primary 一遍。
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
  -primary-file "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_plugin.o"
# 配置声明契约文件（二期契约段）：primary 一遍。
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
  -primary-file "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_pluginconfig.o"
# 配置表单文件（天气根治拆分）：primary 一遍。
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
  -primary-file "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_pluginconfigform.o"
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
  -primary-file "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_pluginconfiglayout.o"
# 插件宿主拆分文件（阶段四）：primary 一遍。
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
  -primary-file "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_pluginnet.o"
# 插件宿主拆分文件（阶段四）：primary 一遍。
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
  -primary-file "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_pluginnettransport.o"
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
 -primary-file "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_plugintriggers.o"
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
 -primary-file "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_plugincommands.o"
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
 -primary-file "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_plugintriggerui.o"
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
 -primary-file "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_pluginai.o"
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
 -primary-file "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_pluginaiui.o"
# 插件宿主拆分文件（阶段四）：primary 一遍。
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
  -primary-file "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_pluginhost.o"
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
  -primary-file "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHost.swift"  "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_plugin_host_call.o"
# 界面操控引擎拆分文件（2.0.0 整批）：primary 一遍。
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
 -primary-file "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_pluginhostops.o"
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
  -primary-file "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_uidrive.o"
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
  -primary-file "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_uidrivetools.o"
# 插件宿主拆分文件（阶段四）：primary 一遍。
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
  -primary-file "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_pluginsettings.o"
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
  -primary-file "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_pluginsettings_actions.o"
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
  -primary-file "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_pluginstorefilter.o"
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
  -primary-file "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_plugintools.o"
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
  -primary-file "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_events.o"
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
  -primary-file "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_pluginindex.o"
# 插件索引真分页文件（2026-12-31）：primary 一遍。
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
  -primary-file "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_pluginindexpage.o"
# 桥工具拆分文件（refactor_godfile_round2 媒体+桥工具道）：primary 一遍。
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
  -primary-file "$HERE/MomentBridgeSettingsTools.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_settingstools.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$IOSDIR/bindings/moment_ffi.swift" \
  "$HERE/MomentApp.swift" "$HERE/MomentLaunch.swift" \
  "$HERE/MomentOps.swift" "$HERE/MomentRescue.swift" \
  "$HERE/MomentDrag.swift" "$HERE/MomentDragLift.swift" \
  "$HERE/MomentBridgeProtocol.swift" \
  "$HERE/MomentBridgeTransport.swift" \
  "$HERE/MomentBridge.swift" "$HERE/MomentBridgeTools.swift" \
  "$HERE/MomentBridgeRestore.swift" \
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeOps.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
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
  $COMMON -o "$OUT/bridge_ops.o"
# 桥运维拆分文件（refactor_godfile_round2 尾批 F 道）：primary 一遍。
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
  -primary-file "$HERE/MomentBridgeOpsCommand.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/bridge_opscommand.o"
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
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
  $COMMON -o "$OUT/bridge_settings.o"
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentCardStyleCore.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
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
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentCardAuthorFallback.swift" \
  "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" \
  "$HERE/MomentCardLayoutHosts.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/card_style_core.o"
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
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
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  "$HERE/MomentCardAuthorFallback.swift" \
  "$HERE/MomentCardLayout.swift" \
  "$HERE/MomentCardLayoutHosts.swift" \
  "$HERE/MomentBlockLayout.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  $COMMON -o "$OUT/card_style_settings.o"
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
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
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  "$HERE/MomentCardAuthorFallback.swift" \
  "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" \
  "$HERE/MomentCardLayoutHosts.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  $COMMON -o "$OUT/export_theme_settings.o"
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentCardAuthorFallback.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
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
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" \
  "$HERE/MomentCardLayoutHosts.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/card_author_fallback.o"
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
  "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentBridgeScenarios.swift" \
  "$HERE/MomentBridgeUITest.swift" "$HERE/TitleTextField.swift" \
  "$HERE/TitleTapCaret.swift" \
  "$HERE/MomentLiveOps.swift" "$HERE/MomentLiveOpsLabels.swift" \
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
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  "$HERE/MomentCardAuthorFallback.swift" \
  "$HERE/MomentCardLayoutHosts.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  "$HERE/MomentLiveOpsNotify.swift" \
  $COMMON -o "$OUT/card_layout.o"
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayout.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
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
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  "$HERE/MomentCardAuthorFallback.swift" \
  "$HERE/MomentCardLayoutHosts.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  $COMMON -o "$OUT/block_layout.o"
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentCardLayoutHosts.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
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
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  "$HERE/MomentCardAuthorFallback.swift" \
  "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" \
  "$HERE/MomentCardStyleSettings.swift" \
  "$HERE/MomentThemeLayout.swift" "$HERE/MomentLiveStyle.swift" \
  "$HERE/MomentThemeLayoutDetail.swift" \
  "$HERE/MomentExportThemeSettings.swift" \
  "$HERE/MomentBridgeIdentity.swift" \
  "$HERE/MomentBridgePluginData.swift" \
  "$HERE/MomentBridgePluginDetailScope.swift" \
  "$HERE/MomentExportPdfDrawList.swift" \
  $COMMON -o "$OUT/card_layout_hosts.o"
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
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
  $COMMON -o "$OUT/bridge_extux.o"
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
  "$HERE/MomentInputLatency.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  -primary-file "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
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
  $COMMON -o "$OUT/bridge_plugin_detail.o"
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
  "$HERE/MomentInputLatency.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  -primary-file "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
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
  $COMMON -o "$OUT/bridge_pluginskeleton.o"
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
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
  $COMMON -o "$OUT/bridge_advanced.o"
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentPermissionsView.swift" \
  "$HERE/MomentBridgeSettings.swift" \
  "$HERE/MomentBridgeExtUX.swift" \
  "$HERE/MomentBridgePluginDetail.swift" \
  "$HERE/MomentBridgePluginSkeleton.swift" \
  "$HERE/MomentBridgeAdvanced.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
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
  $COMMON -o "$OUT/permissions_view.o"
# 编辑器转场宿主（0.9.50 呈现重构）：同拆分例，
# 以 -primary-file 出 transition.o。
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
  "$HERE/MomentInputLatency.swift" \
  -primary-file "$HERE/MomentEditorTransition.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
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
  $COMMON -o "$OUT/transition.o"
# 编辑器转场拆分文件（refactor_godfile_round2 尾批 F 道）：primary 一遍。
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
  -primary-file "$HERE/MomentEditorSeatNav.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/editor_seatnav.o"
# 编辑器转场拆分文件（refactor_godfile_round2 尾批 F 道）：primary 一遍。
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
  -primary-file "$HERE/MomentEditorTransitionHost.swift" "$HERE/MomentNavSwipeBack.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/editor_transitionhost.o"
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
  -primary-file "$HERE/MomentNavSwipeBack.swift" "$HERE/MomentEditorTransitionHost.swift" \
  "$HERE/MomentPersistedLedger.swift" \
  "$HERE/MomentIcons.swift" "$HERE/MomentPermIcons.swift" \
  "$HERE/MomentIconPack.swift" \
  "$HERE/MomentImageViews.swift" \
"$HERE/MomentHome.swift" "$HERE/MomentSimScenes.swift" "$HERE/MomentSimKbScenes.swift" "$HERE/MomentSimHomeGrid.swift" "$HERE/MomentSimKbCornerScenes.swift" "$HERE/MomentSimKbCornerDump.swift" "$HERE/MomentSimSearchRotate.swift" "$HERE/MomentSimAuditMd.swift" "$HERE/MomentSimSlashSeq.swift" "$HERE/MomentSimAuditPlain.swift" "$HERE/MomentSimSettle.swift" "$HERE/MomentSimNext.swift" "$HERE/MomentSimExistingBlock.swift" "$HERE/MomentSimCaretEnter.swift" "$HERE/MomentSimCaretAnchor.swift" "$HERE/MomentSimCaretAnchorMeasure.swift" "$HERE/MomentSimComposeReal.swift" "$HERE/MomentSimKbAvoid.swift" "$HERE/MomentSimKbEmptyTail.swift" "$HERE/MomentSimWatchdog.swift" "$HERE/MomentSimKbSlashInsert.swift" "$HERE/MomentSimMixHeadBold.swift" "$HERE/MomentSimLineXA.swift" "$HERE/MomentSimLineXC1.swift" "$HERE/MomentSimUndoBlocks.swift" "$HERE/MomentSimLineXC2.swift" "$HERE/MomentSimCaretJump.swift" "$HERE/MomentSimBgColorHold.swift" "$HERE/MomentSimBgPopFlush.swift" "$HERE/MomentSimCalloutParity.swift" "$HERE/MomentEmptyNote.swift" "$HERE/MomentSimEmptyNote.swift" "$HERE/MomentSimSelfVerify.swift" "$HERE/MomentSimBridgeScenes.swift" "$HERE/MomentSimSubpageAudit.swift" \
  "$HERE/MomentHomePerf.swift" \
  "$HERE/MomentHomeHeader.swift" \
  "$HERE/MomentHomeRows.swift" \
"$HERE/MomentAvatarPress.swift" "$HERE/MomentHomeDerive.swift" "$HERE/MomentHomeAvatar.swift" "$HERE/MomentHomeScroll.swift" "$HERE/MomentHomeListRows.swift" "$HERE/MomentHomeGrid.swift" "$HERE/MomentHomeGridEmpty.swift" "$HERE/MomentHomeMultiSelect.swift" "$HERE/MomentHomeMultiExportOptions.swift" "$HERE/MomentMultiExportCore.swift" "$HERE/MomentLibraryLoad.swift" "$HERE/MomentLibraryDeletion.swift" "$HERE/MomentLibraryPersist.swift" "$HERE/MomentLibraryBackup.swift" "$HERE/MomentLibraryMdImport.swift" "$HERE/MomentLibraryLinks.swift" "$HERE/MomentEditorBlockRow.swift" "$HERE/MomentEditorHeader.swift" "$HERE/MomentEditorHeaderCapsule.swift" "$HERE/MomentEditorMenus.swift" "$HERE/MomentEditorMdBar.swift" "$HERE/MomentEditorModelMd.swift" "$HERE/MomentEditorModelMdEnter.swift" "$HERE/MomentScalarGrapheme.swift" "$HERE/MomentEditorMdPreviewMap.swift" "$HERE/MomentMdTextGroupView.swift" "$HERE/MomentMdPreviewView.swift" "$HERE/MomentScrollArm.swift" "$HERE/MomentSingleHostFace.swift" "$HERE/MomentSimLineXB.swift" "$HERE/MomentEditorModelMdHandoff.swift" "$HERE/MomentEditorModelMixMap.swift" "$HERE/MomentEditorModelHistory.swift" "$HERE/MomentEditorModelHistorySlash.swift" "$HERE/MomentEditorBg.swift" "$HERE/MomentEditorModelBlocks.swift" "$HERE/MomentEditorModelNav.swift" "$HERE/MomentEditorModelSlash.swift" "$HERE/MomentEditorModelSlashDetect.swift" "$HERE/MomentEditorModelSlashCmds.swift" "$HERE/MomentEditorModelCards.swift" "$HERE/MomentCardAuthorFallback.swift" "$HERE/MomentEditorModelDragExport.swift" "$HERE/MomentBridgeScenariosRead.swift" "$HERE/MomentBridgeScenariosOps.swift" "$HERE/MomentBridgeScenariosWrite.swift" "$HERE/MomentBridgeScenariosWriteDelete.swift" "$HERE/MomentBridgeScenariosWriteRecycle.swift" "$HERE/MomentBridgeScenariosWriteDrag.swift" "$HERE/MomentBridgeScenariosSnapshot.swift" "$HERE/MomentBridgeScenariosTools.swift" "$HERE/MomentBridgeUITestEditor.swift" "$HERE/MomentBridgeUITestHashtag.swift" "$HERE/MomentBridgeUITestTapFocus.swift" "$HERE/MomentBridgeUITestMath.swift" "$HERE/MomentBridgeUITestBlocks.swift" "$HERE/MomentBridgeUITestImage.swift" "$HERE/MomentBridgeUITestHome.swift" "$HERE/MomentBridgeUITestCover.swift" "$HERE/MomentBridgeUITestSettings.swift" "$HERE/MomentBridgeUITestChrome.swift" "$HERE/MomentBridgeUITestMedia.swift" "$HERE/MomentSettingsBackup.swift" "$HERE/MomentBridgePluginPhase3.swift" "$HERE/MomentUserGuide.swift" "$HERE/MomentSettingsLanguage.swift" "$HERE/MomentSettingsAdvanced.swift" "$HERE/MomentBridgeUITestFixture.swift" "$HERE/MomentBridgeUITestDriver.swift" "$HERE/MomentBridgeUITestDriverRun.swift" "$HERE/MomentBridgeScenariosEngine.swift" "$HERE/MomentBridgeScenariosCleanup.swift" "$HERE/MomentBridgeUITestGallery.swift" "$HERE/MomentBridgeUITestProbes.swift" "$HERE/MomentMediaPin.swift" "$HERE/MomentMediaBg.swift" "$HERE/MomentMediaGeneration.swift" "$HERE/MomentMediaPrefetch.swift" "$HERE/MomentMediaAvatar.swift" "$HERE/MomentMediaThumbStore.swift" "$HERE/MomentImageLoader.swift" "$HERE/MomentBridgeReadTools.swift" "$HERE/MomentBridgePluginTools.swift" "$HERE/MomentBridgeWriteSupport.swift" "$HERE/MomentBridgeEditorTools.swift" "$HERE/MomentBridgeWriteTools.swift" "$HERE/MomentBridgeCrypto.swift" "$HERE/MomentBridgeBodyTools.swift" "$HERE/MomentBridgeBatch.swift" "$HERE/MomentBridgePlugin.swift" "$HERE/MomentBridgePluginConfig.swift" "$HERE/MomentBridgePluginConfigForm.swift" "$HERE/MomentBridgePluginConfigLayout.swift" "$HERE/MomentBridgePluginNet.swift" "$HERE/MomentBridgePluginNetTransport.swift" "$HERE/MomentBridgePluginHost.swift" "$HERE/MomentBridgePluginHostCall.swift" "$HERE/MomentBridgePluginHostOps.swift" "$HERE/MomentBridgePluginTriggers.swift" "$HERE/MomentBridgePluginCommands.swift" "$HERE/MomentBridgePluginTriggerUI.swift" "$HERE/MomentBridgePluginAI.swift" "$HERE/MomentBridgePluginAIUI.swift" "$HERE/MomentBridgeUIDrive.swift" "$HERE/MomentBridgeUIDriveTools.swift" "$HERE/MomentBridgePluginSettings.swift" "$HERE/MomentBridgePluginSettingsActions.swift" "$HERE/MomentBridgePluginStoreFilter.swift" "$HERE/MomentBridgeEvents.swift" "$HERE/MomentBridgePluginIndex.swift" "$HERE/MomentBridgePluginIndexPage.swift" "$HERE/MomentBridgeSettingsTools.swift" "$HERE/MomentCardBlockView.swift" "$HERE/MomentCardLayout.swift" "$HERE/MomentBlockLayout.swift" "$HERE/MomentCardLayoutHosts.swift" "$HERE/MomentAttachmentBlocks.swift" "$HERE/MomentLibraryTypes.swift" "$HERE/MomentLibrarySeed.swift" "$HERE/MomentEditorViewPanels.swift" "$HERE/MomentEditorPanelFocus.swift" "$HERE/MomentEditorCompose.swift" "$HERE/MomentEditorSelectAll.swift" "$HERE/MomentEditorViewContent.swift" "$HERE/MomentEditorCaretFollow.swift" "$HERE/MomentBridgeScenariosRestore.swift" "$HERE/MomentBridgeUITestSlash.swift" "$HERE/MomentBridgeUITestEnterSplit.swift" "$HERE/MomentBridgeUITestMdDualState.swift" "$HERE/MomentBridgeUITestMdDualStateCycles.swift" "$HERE/MomentBridgeUITestMathSteps.swift" "$HERE/MomentBridgeUITestSettingsRoutes.swift" "$HERE/MomentBridgeUITestTapMatrix.swift" "$HERE/MomentBridgeUITestCoverBucket.swift" "$HERE/MomentEditorSeatNav.swift" "$HERE/MomentBridgeUITestBg.swift" "$HERE/MomentBridgeUITestBgSheet.swift" "$HERE/MomentBridgeUITestTitle.swift" "$HERE/MomentMemoBackground.swift" "$HERE/MomentBridgePairing.swift" "$HERE/MomentBridgeUITestHomeActions.swift" "$HERE/MomentBridgeUITestUndoTail.swift" "$HERE/MomentEditorTextCoordinator.swift" "$HERE/MomentMdSingleHost.swift" "$HERE/MomentMdSingleHostPieces.swift" "$HERE/MomentBridgeScenariosLang.swift" "$HERE/MomentEditorBlockRowDrag.swift" "$HERE/MomentBridgeOpsCommand.swift" "$HERE/MomentSplash.swift" "$HERE/MomentGestureHint.swift" "$HERE/MomentDragTarget.swift" "$HERE/MomentBridgeUITestDragCross.swift" "$HERE/MomentBridgeScenariosWriteSelect.swift" "$HERE/MomentEditorInline.swift" "$HERE/MomentEditorInlineHighlight.swift" "$HERE/MomentEditorRunMap.swift" "$HERE/MomentEditorRunView.swift" "$HERE/MomentEditorRunCoordinator.swift" "$HERE/MomentEditorRunPaste.swift" "$HERE/MomentEditorRunSpan.swift" "$HERE/MomentEditorRunKeys.swift" "$HERE/MomentEditorRunLayout.swift" "$HERE/MomentEditorRunLayoutFill.swift" "$HERE/MomentEditorRunSig.swift" "$HERE/MomentEditorRunDecor.swift" "$HERE/MomentEditorRunRow.swift" "$HERE/MomentHomeGridSwipe.swift" "$HERE/MomentSimHomeGridSwipe.swift" "$HERE/MomentSimHomeListSwipe.swift" \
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
  $COMMON -o "$OUT/nav_swipeback.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$HERE/MomentInputLatency.swift" \
  "$IOSDIR/bindings/moment_ffi.swift" \
  -primary-file "$HERE/MomentBridgePluginAttachments.swift" \
  "$HERE/MomentTreeWait.swift" \
  "$HERE/MomentStatusBarEngine.swift" \
  "$HERE/MomentStatusBarRoot.swift" \
  "$HERE/MomentStatusBarPixel.swift" \
  "$HERE/MomentBlockKind.swift" \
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
  $COMMON -o "$OUT/bridge_pluginattachments.o"
