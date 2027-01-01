import argparse
import os
import pandas as pd
from clustering import run_clustering_experiments, get_feature_names
from plotting import plot_metrics, compute_tsne_features, generate_dashboard, generate_table1_report, plot_correlation_matrix, generate_feature_importance_plot, generate_anova_plot

def main():
    parser = argparse.ArgumentParser(description="Run Global Taxonomy Clustering")
    parser.add_argument('--model', type=str, choices=['CAM22', 'WINT'], default='CAM22',
                        help='Temperature model to use (CAM22 or WINT)')
    args = parser.parse_args()
    
    model_name = args.model
    
    # Paths
    base_dir = '../rf_global_clustering' ## change this line if you are working on different computer/folder
    data_path = os.path.join(base_dir, 'data', 'Data_Global_R1Prop.csv')
    meta_path = os.path.join(base_dir, 'data', 'Data_Global_R1Meta.csv')
    codes_dir = os.path.join(base_dir, 'codes')
    figures_dir = os.path.join(base_dir, 'figures')
    results_dir = os.path.join(base_dir, 'results')
    
    # Create dirs if they don't exist
    os.makedirs(codes_dir, exist_ok=True)
    os.makedirs(figures_dir, exist_ok=True)
    os.makedirs(results_dir, exist_ok=True)
    
    meta_df = pd.read_csv(meta_path)
    
    for depth_type in ['Neg', 'Pos']:
        print(f"\n--- Running experiments for {depth_type} Depth ({model_name}) ---")
        
        # 1. Run clustering
        features = get_feature_names(depth_type, model_name)
        subset_df, metrics_df = run_clustering_experiments(data_path, depth_type, model_name, k_range=range(3, 11))
        
        # Save metrics
        metrics_path = os.path.join(results_dir, f'clustering_metrics_{depth_type}_{model_name}.csv')
        metrics_df.to_csv(metrics_path, index=False)
        print(f"Saved metrics to {metrics_path}")
        
        # 2. Plot Metrics
        plot_metrics(metrics_df, depth_type, model_name, output_dir=figures_dir)
        
        # 3. Correlation Matrix
        plot_correlation_matrix(subset_df, features, depth_type, model_name, figures_dir)
        
        # 4. Compute t-SNE features once
        print("Computing t-SNE features...")
        subset_df = compute_tsne_features(subset_df, features)
        
        # 5. Generate Dashboards and Table 1 Reports for all configurations
        print("Generating dashboards and reports...")
        algos = ['KMeans', 'GMM', 'Agglomerative']
        for algo in algos:
            for k in range(3, 11):
                generate_dashboard(
                    subset_df, depth_type, model_name, features, 
                    algo=algo, k=k, output_dir=figures_dir
                )
                generate_table1_report(
                    subset_df, meta_df, depth_type, model_name, features,
                    algo=algo, k=k, output_dir=results_dir
                )
                generate_feature_importance_plot(
                    subset_df, features, depth_type, model_name, 
                    algo=algo, k=k, output_dir=figures_dir
                )
                generate_anova_plot(
                    subset_df, features, depth_type, model_name, 
                    algo=algo, k=k, output_dir=figures_dir
                )
        
        # Save clustered dataset
        clustered_data_path = os.path.join(results_dir, f'clustered_data_{depth_type}_{model_name}.csv')
        subset_df.to_csv(clustered_data_path, index=False)
        print(f"Saved clustered dataset to {clustered_data_path}")

if __name__ == "__main__":
    main()
