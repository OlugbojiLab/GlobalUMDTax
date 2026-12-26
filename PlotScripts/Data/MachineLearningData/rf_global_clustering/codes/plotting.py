import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns
from sklearn.manifold import TSNE
from sklearn.ensemble import RandomForestClassifier
from scipy.stats import f_oneway
import os

sns.set_theme(style="whitegrid", context="paper", font_scale=1.5)

def plot_metrics(metrics_df, depth_type, model_name, output_dir):
    """Plot clustering metrics to help determine the best k."""
    fig, axes = plt.subplots(1, 3, figsize=(20, 6))
    fig.suptitle(f'Clustering Metrics for {depth_type} Depth ({model_name})', fontsize=20, fontweight='bold')
    
    sns.lineplot(data=metrics_df, x='k', y='Silhouette', hue='Algorithm', marker='o', linewidth=2.5, markersize=10, ax=axes[0])
    axes[0].set_title('Silhouette Score (Higher is Better)', fontsize=16)
    
    sns.lineplot(data=metrics_df, x='k', y='Davies_Bouldin', hue='Algorithm', marker='o', linewidth=2.5, markersize=10, ax=axes[1])
    axes[1].set_title('Davies-Bouldin Index (Lower is Better)', fontsize=16)
    
    sns.lineplot(data=metrics_df, x='k', y='Calinski_Harabasz', hue='Algorithm', marker='o', linewidth=2.5, markersize=10, ax=axes[2])
    axes[2].set_title('Calinski-Harabasz Index (Higher is Better)', fontsize=16)
    
    plt.tight_layout()
    plt.savefig(os.path.join(output_dir, f'metrics_{depth_type}_{model_name}.png'), dpi=300, bbox_inches='tight')
    plt.close()

def plot_correlation_matrix(df, features, depth_type, model_name, output_dir):
    """Plots a correlation matrix of the selected features."""
    plt.figure(figsize=(12, 10))
    corr = df[features].corr()
    sns.heatmap(corr, annot=True, cmap='RdBu_r', fmt=".2f", vmin=-1, vmax=1, square=True, cbar_kws={"shrink": .8}, annot_kws={'size': 12})
    plt.title(f'Correlation Matrix: {depth_type} Depth ({model_name})', fontsize=18, fontweight='bold')
    plt.tight_layout()
    plt.savefig(os.path.join(output_dir, f'correlation_{depth_type}_{model_name}.png'), dpi=300, bbox_inches='tight')
    plt.close()

def compute_tsne_features(df, features):
    """Computes t-SNE once for the dataset to save computation time."""
    scaled_cols = [f'{feat}_scaled' for feat in features]
    X_scaled = df[scaled_cols].values
    
    tsne = TSNE(n_components=2, random_state=42)
    tsne_results = tsne.fit_transform(X_scaled)
    
    df['tsne_1'] = tsne_results[:, 0]
    df['tsne_2'] = tsne_results[:, 1]
    return df

def generate_dashboard(df, depth_type, model_name, features, algo, k, output_dir='.'):
    """Plots a dashboard for a specific clustering result."""
    
    # Dashboard Plot
    fig = plt.figure(figsize=(24, 12))
    fig.suptitle(f'Clustering Dashboard: {depth_type} Depth ({model_name}) | {algo} k={k}', fontsize=22, fontweight='bold')
    
    # Grid specification: 2 rows, 5 columns.
    # t-SNE takes first 2 columns. Features take the remaining 3 columns.
    gs = fig.add_gridspec(2, 5)
    
    # 1. t-SNE Plot
    ax_tsne = fig.add_subplot(gs[:, 0:2])
    cluster_col = f'{algo}_k{k}'
    sns.scatterplot(
        x='tsne_1', y='tsne_2',
        hue=cluster_col,
        palette=sns.color_palette("Set2", k),
        data=df,
        legend="full",
        alpha=0.9,
        s=80,
        ax=ax_tsne
    )
    ax_tsne.set_title('t-SNE Visualization', fontsize=18)
    
    # 2. Feature distributions across clusters
    for i, feat in enumerate(features):
        row = i // 3
        col = (i % 3) + 2
        ax_feat = fig.add_subplot(gs[row, col])
        sns.boxplot(x=cluster_col, y=feat, data=df, ax=ax_feat, palette="Set2")
        ax_feat.set_title(f'{feat}', fontsize=14)
        ax_feat.set_xlabel('Cluster')
        ax_feat.set_ylabel('') # Save space
        
    plt.tight_layout(rect=[0, 0.03, 1, 0.95])
    plt.savefig(os.path.join(output_dir, f'dashboard_{depth_type}_{model_name}_{algo}_k{k}.png'), dpi=300, bbox_inches='tight')
    plt.close()

def generate_table1_report(df, meta_df, depth_type, model_name, features, algo, k, output_dir='.'):
    """Generates a summary report akin to Table 1 in the paper."""
    cluster_col = f'{algo}_k{k}'
    
    # Merge with meta_df on StationName
    merged_df = pd.merge(df, meta_df[['StationName', 'Continent']], on='StationName', how='left')
    
    # The columns we want to summarize: 
    # Count, Temp, ln(Q^-1), dVs
    # Map them from features
    temp_col = [f for f in features if 'Temperature' in f][0]
    att_col = [f for f in features if 'Attenuation' in f][0]
    dvs_col = [f for f in features if 'dVs' in f][0]
    
    # Global summary
    global_summary = merged_df.groupby(cluster_col).agg(
        Count=('StationName', 'count'),
        Temp_mean=(temp_col, 'mean'),
        Temp_std=(temp_col, 'std'),
        Att_mean=(att_col, 'mean'),
        Att_std=(att_col, 'std'),
        dVs_mean=(dvs_col, 'mean'),
        dVs_std=(dvs_col, 'std')
    ).reset_index()
    global_summary['Region'] = 'Global'
    
    # Regional summary
    regional_summary = merged_df.groupby([cluster_col, 'Continent']).agg(
        Count=('StationName', 'count'),
        Temp_mean=(temp_col, 'mean'),
        Temp_std=(temp_col, 'std'),
        Att_mean=(att_col, 'mean'),
        Att_std=(att_col, 'std'),
        dVs_mean=(dvs_col, 'mean'),
        dVs_std=(dvs_col, 'std')
    ).reset_index()
    regional_summary.rename(columns={'Continent': 'Region'}, inplace=True)
    
    # Combine
    combined = pd.concat([global_summary, regional_summary], ignore_index=True)
    
    # Format strings
    combined['Class (Cluster)'] = combined[cluster_col]
    combined['Temp (C)'] = combined.apply(lambda r: f"{r['Temp_mean']:.0f} +/- {r['Temp_std']:.0f}" if pd.notnull(r['Temp_std']) else f"{r['Temp_mean']:.0f}", axis=1)
    combined['ln(Q^-1)'] = combined.apply(lambda r: f"{r['Att_mean']:.2f} +/- {r['Att_std']:.2f}" if pd.notnull(r['Att_std']) else f"{r['Att_mean']:.2f}", axis=1)
    combined['dVs (%)'] = combined.apply(lambda r: f"{r['dVs_mean']:.2f} +/- {r['dVs_std']:.2f}" if pd.notnull(r['dVs_std']) else f"{r['dVs_mean']:.2f}", axis=1)
    
    report_df = combined[['Class (Cluster)', 'Region', 'Count', 'Temp (C)', 'ln(Q^-1)', 'dVs (%)']].copy()
    
    # Sort
    report_df.sort_values(by=['Class (Cluster)', 'Region'], inplace=True)
    
    # Save
    report_path = os.path.join(output_dir, f'Table1_Report_{depth_type}_{model_name}_{algo}_k{k}.csv')
    report_df.to_csv(report_path, index=False)
    # print(f"Saved report to {report_path}") # Removed print to reduce clutter when doing it for all k
    return report_df

def generate_feature_importance_plot(df, features, depth_type, model_name, algo, k, output_dir='.'):
    """Generates a One-vs-Rest Random Forest feature importance plot per cluster."""
    cluster_col = f'{algo}_k{k}'
    X = df[features].values
    y = df[cluster_col].values
    
    fig, axes = plt.subplots(1, k, figsize=(6*k, 6), sharey=True)
    if k == 1:
        axes = [axes]
    fig.suptitle(f'Feature Importance (RF One-vs-Rest): {depth_type} Depth ({model_name}) | {algo} k={k}', fontsize=20, fontweight='bold')
    
    for c in range(k):
        # Binary target: 1 if in cluster c, 0 otherwise
        y_binary = (y == c).astype(int)
        
        rf = RandomForestClassifier(n_estimators=100, random_state=42)
        rf.fit(X, y_binary)
        
        importances = rf.feature_importances_
        indices = np.argsort(importances)[::-1]
        sorted_features = [features[i] for i in indices]
        sorted_importances = importances[indices]
        
        ax = axes[c]
        sns.barplot(x=sorted_importances, y=sorted_features, ax=ax, palette="viridis")
        ax.set_title(f'Cluster {c}', fontsize=16)
        ax.set_xlabel('Gini Importance', fontsize=12)
        if c == 0:
            ax.set_ylabel('Features', fontsize=12)
        
    plt.tight_layout()
    plt.savefig(os.path.join(output_dir, f'feature_importance_{depth_type}_{model_name}_{algo}_k{k}.png'), dpi=300, bbox_inches='tight')
    plt.close()

def generate_anova_plot(df, features, depth_type, model_name, algo, k, output_dir='.'):
    """Generates an ANOVA F-value plot to see which features vary most across clusters."""
    cluster_col = f'{algo}_k{k}'
    
    f_values = []
    p_values = []
    
    for feat in features:
        # Group data by cluster for the current feature
        groups = [df[df[cluster_col] == c][feat].values for c in range(k)]
        
        # In case a cluster is empty or has zero variance, handle gracefully
        try:
            f_stat, p_val = f_oneway(*groups)
        except Exception:
            f_stat, p_val = 0, 1
            
        f_values.append(f_stat)
        p_values.append(p_val)
        
    anova_df = pd.DataFrame({
        'Feature': features,
        'F_Value': f_values,
        'P_Value': p_values
    }).sort_values(by='F_Value', ascending=False)
    
    plt.figure(figsize=(10, 6))
    sns.barplot(x='F_Value', y='Feature', data=anova_df, palette="magma")
    plt.title(f'ANOVA F-Values across Clusters: {depth_type} Depth ({model_name}) | {algo} k={k}', fontsize=18, fontweight='bold')
    plt.xlabel('F-Value (Higher = Larger variance between clusters)')
    plt.ylabel('Features')
    plt.tight_layout()
    plt.savefig(os.path.join(output_dir, f'anova_{depth_type}_{model_name}_{algo}_k{k}.png'), dpi=300, bbox_inches='tight')
    plt.close()

