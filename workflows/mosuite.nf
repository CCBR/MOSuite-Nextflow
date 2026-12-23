include { create_multiOmicDataSet_from_files } from '../modules/local/mosuite/create_multiOmicDataSet_from_files/'
include { clean_raw_counts } from '../modules/local/mosuite/clean_raw_counts/'
include { filter_counts } from '../modules/local/mosuite/filter_counts/'
include { normalize_counts } from '../modules/local/mosuite/normalize_counts/'
include { batch_correct_counts } from '../modules/local/mosuite/batch_correct_counts/'
include { diff_counts } from '../modules/local/mosuite/diff_counts/'
include { filter_diff } from '../modules/local/mosuite/filter_diff/'
include { plot_expr_heatmap } from '../modules/local/mosuite/plot_expr_heatmap/'
include { plot_corr_heatmap } from '../modules/local/mosuite/plot_corr_heatmap/'
include { plot_pca_2d } from '../modules/local/mosuite/plot_pca_2d/'
include { plot_pca_3d } from '../modules/local/mosuite/plot_pca_3d/'
include { plot_volcano_enhanced } from '../modules/local/mosuite/plot_volcano_enhanced/'
include { plot_volcano_summary } from '../modules/local/mosuite/plot_volcano_summary/'
include { plot_venn_diagram } from '../modules/local/mosuite/plot_venn_diagram/'
include { write_multiOmicDataSet_properties } from '../modules/local/mosuite/write_multiOmicDataSet_properties/'

workflow MOSUITE {
    take:
    ch_input
    create_args
    clean_args
    filter_args
    normalize_args
    batch_args
    diff_args
    filter_diff_args
    heatmap_args
    pca_2d_args
    pca_3d_args
    volcano_enhanced_args
    volcano_summary_args
    venn_args
    moo_properties_output_dir
    corr_heatmap_args

    main:
    create_multiOmicDataSet_from_files(ch_input, create_args)
    clean_raw_counts(create_multiOmicDataSet_from_files.out.moo, clean_args)
    filter_counts(clean_raw_counts.out.moo, filter_args)
    normalize_counts(filter_counts.out.moo, normalize_args)
    batch_correct_counts(normalize_counts.out.moo, batch_args)
    diff_counts(filter_counts.out.moo, diff_args)
    filter_diff(diff_counts.out.moo, filter_diff_args)
    plot_expr_heatmap(normalize_counts.out.moo, heatmap_args)
    plot_corr_heatmap(normalize_counts.out.moo, corr_heatmap_args)
    plot_pca_2d(normalize_counts.out.moo, pca_2d_args)
    plot_pca_3d(normalize_counts.out.moo, pca_3d_args)
    plot_volcano_enhanced(filter_diff.out.moo, volcano_enhanced_args)
    plot_volcano_summary(filter_diff.out.moo, volcano_summary_args)
    plot_venn_diagram(filter_diff.out.moo, venn_args)
    write_multiOmicDataSet_properties(filter_diff.out.moo, moo_properties_output_dir)

    emit:
    create_moo = create_multiOmicDataSet_from_files.out.moo
    clean_moo = clean_raw_counts.out.moo
    clean_figures = clean_raw_counts.out.figures
    filter_moo = filter_counts.out.moo
    filter_figures = filter_counts.out.figures
    filter_tables = filter_counts.out.tables
    normalize_moo = normalize_counts.out.moo
    normalize_figures = normalize_counts.out.figures
    batch_moo = batch_correct_counts.out.moo
    batch_figures = batch_correct_counts.out.figures
    diff_moo = diff_counts.out.moo
    diff_figures = diff_counts.out.figures
    diff_table = diff_counts.out.table
    filter_diff_moo = filter_diff.out.moo
    filter_diff_figures = filter_diff.out.figures
    heatmap_moo = plot_expr_heatmap.out.moo
    heatmap_figures = plot_expr_heatmap.out.figures
    corr_heatmap_figures = plot_corr_heatmap.out.figures
    pca_2d_figures = plot_pca_2d.out.figures
    pca_2d_html = plot_pca_2d.out.html
    pca_3d_figures = plot_pca_3d.out.figures
    volcano_enhanced_data = plot_volcano_enhanced.out.data
    volcano_enhanced_figures = plot_volcano_enhanced.out.figures
    volcano_summary_data = plot_volcano_summary.out.data
    volcano_summary_figures = plot_volcano_summary.out.figures
    venn_data = plot_venn_diagram.out.data
    venn_figures = plot_venn_diagram.out.figures
    moo_properties = write_multiOmicDataSet_properties.out.properties
}
