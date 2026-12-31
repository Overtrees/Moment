//! Mynote Rust Core：文档模型与备份格式。
//! 阶段 1 目标只有一个——独立读写现有笔记数据且往返无损，
//! 格式逐字节沿用现网块 JSON + ZIP 备份，不新造格式。

pub mod attach;
pub mod backup;
pub mod base64;
pub mod backup_zip;
pub mod block_layout;
pub mod card_layout;
pub mod theme_layout;
pub mod escape;
pub mod export_html;
pub mod export_image;
pub mod export_md;
pub mod export_theme;
pub mod export_text;
pub mod fmt;
pub mod hash;
pub mod inline_atom;
pub mod inline_editor;
pub mod inline_html;
pub mod mark_children;
pub mod mark_grammar;
pub mod mathml;
pub mod md;
pub mod md_asset;
pub mod merge;
pub mod migrate;
pub mod model;
pub mod preview;
pub mod recycle;
pub mod save_gen;
pub mod search;
pub mod slash_spec;
pub mod substitute;
pub mod text_rules;
pub mod wiki;
pub mod weather;
pub mod zip_store;

pub use backup::{AttachmentMeta, BackupFile, Manifest};
pub use escape::{escape_attr, escape_text};
pub use hash::{fnv1a_64, fnv1a_64_update, library_hash, FNV1A_64_OFFSET};
pub use backup_zip::{
    read_backup_zip_from, read_backup_zip_migrated_from, write_backup_zip_to, AttachmentSink,
    AttachmentSource, BackupPackage, BackupStats, BackupZipError, BackupZipWriter,
    CollectingSink, CountingSink, Result as BackupZipResult, QUARANTINE_ENTRY,
};
pub use merge::{
    merged_avatars, merged_manifest, plan_merge, MergeConflict, MergeMemoRef,
    MergePlan, MergePreview,
};
pub use migrate::{
    dry_run_value, manifest_parse_lenient, merge_quarantine, normalize_manifest_value,
    normalize_stock_value, normalize_value, MigrationStats, StockNormalization,
};
pub use inline_atom::{
    atom_body_draft, atom_callout_variant, atom_children_to_draft, atom_md_has_header,
    atom_to_md, code_lang, draft_to_atom_children, is_inline_atom, is_inline_atom_type,
    is_literal_atom_type, is_text_atom_type, make_callout_atom,
    make_code_atom, make_divider_atom, make_formula_atom,
    make_gallery_atom, make_heading_atom, make_image_atom,
    make_image_text_row_atom, make_list_atom, make_list_item,
    make_math_block_atom, make_quote_atom, make_todo_atom,
    md_line_to_children, normalize_callout_variant, normalize_code_lang,
    paragraph_summary_source, paragraph_tag_source, scan_atom_md_at,
    validate_inline_atoms, CALLOUT_VARIANTS, CODE_LANG_CHIPS, INLINE_ATOM_TYPES,
};
pub use inline_editor::{
    editor_html_to_inlines, inlines_to_editor_html, inlines_to_editor_html_painted,
};
pub use inline_html::{html_to_inlines, inlines_to_html, safe_http_only_url, safe_http_url, safe_image_url, split_highlight};
pub use md::{
    looks_like_markdown, md_classify, md_is_block_preview, md_toggle_task, parse_md_document,
    parse_md_document_counted, tag_spans, url_encode, FnItem, InlineSeg, MdBlock, MdItem, MdKind,
    MdParseOutcome, MdTaskToggle,
};
pub use mark_children::marked_children;
pub use mark_grammar::{
    inline_mark_spans, inline_mark_spans_line, replace_inline_face, MarkKind, MarkSpan,
};
pub use mathml::{
    has_math_syntax, looks_like_math_expression, render_mathml, split_math, MathError, MathSegment,
};
pub use save_gen::{CancelOutcome, SaveGenMachine, SaveTicket, SubmitDecision, SubmitOutcome};
pub use search::{
    normalize_search_query, search_haystack, search_haystack_unlocked, search_matches,
    SearchHaystack,
};
pub use slash_spec::{
    slash_source_spec, slash_spec, slash_table_source, SlashSourceSpec, SlashSpec,
    SLASH_SOURCE_SPECS, SLASH_SPECS,
};
pub use model::{
    attachment_refs_in_memo_json, Attrs, BgImageRef, GalleryEntry, Id, Memo,
    MemoLayout, Node, Timestamp,
};
pub use export_image::{
    recompress_data_url, recompress_html_data_images,
    recompress_image_bytes, ExportImageFormat,
    ExportImageOptions, ExportImageTier, EXPORT_IMAGE_COMPACT_QUALITY,
    EXPORT_IMAGE_HIGH_QUALITY_JPEG, EXPORT_IMAGE_HIGH_QUALITY_WEBP, EXPORT_IMAGE_MAX_EDGE,
};
pub use export_md::{
    estimate_single_file_md_bytes, export_md_image,
    export_md_image_with_options, is_export_md_card_block,
    md_recommend_bundle, memo_to_markdown,
    memo_to_markdown_asset_bundle,
    memo_to_markdown_asset_bundle_prefixed,
    memo_to_markdown_asset_bundle_prefixed_with_options,
    memo_to_markdown_with_options, ExportMdFile,
    ExportMdLabels, MdAsset, MdAssetBundle, EXPORT_MD_CARD_TYPES,
    MD_SINGLE_FILE_BUNDLE_RECOMMEND_BYTES,
};
pub use md_asset::{
    parse_md_import_files, rewrite_md_import_file_ids,
    MdImportAsset, MdImportDocument, MdImportFile, MdImportPlan,
};
pub use export_text::{
    dedupe_filenames, export_filename, join_md_document, md_alt,
    md_fence, md_heading_escape, md_link_text, md_quote_lines,
    md_url, md_wrap_marks, merged_markdown,
};
pub use export_html::{
    export_callout_html, export_code_block_html,
    export_decorative_divider_html, export_divider_html,
    export_file_card_html, export_figure_html,
    export_gallery_html, export_heading_html,
    export_img_html, export_img_text_html,
    export_link_card_html, export_link_card_html_styled,
    export_list_html,
    export_media_placeholder_html, export_music_skeleton_html,
    export_paragraph_html, export_quote_html, export_todo_html,
    export_video_html, music_card_export_is_skeleton,
    export_md_tree_html, export_md_tree_html_with_options,
    ExportMdTreeLabels, export_math_html,
};
pub use block_layout::{
    block_declaration_valid, resolve_block_layout,
    resolve_block_style_set, BlockLayoutTokens,
    BlockStyleSet,
};
pub use card_layout::{
    card_layout_host, card_subtitle_author_only,
    resolve_card_layout, resolve_card_layouts_json,
    CardLayoutTokens, EXPORT_CARD_LAYOUT_CSS,
};
pub use export_theme::{
    export_theme_declaration_valid, resolve_export_theme,
    ExportThemeTokens, EXPORT_THEME_CSS,
};
pub use fmt::{compact_for, count_label, format_bytes};
pub use preview::{
    strip_markdown, strip_markdown_preview, strip_tag_tokens,
    summary_fallback, tag_spans_utf16,
};
pub use text_rules::{att_is_image, slash_hl_parts};
pub use wiki::{
    wiki_backlink_ids, wiki_backlink_key, wiki_nav_match_id,
    wiki_nav_requested, wiki_source_fingerprint, wiki_source_text,
    wiki_targets, wiki_targets_of_source, wiki_title_key,
};
