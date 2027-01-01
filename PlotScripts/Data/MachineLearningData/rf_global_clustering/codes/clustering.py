import pandas as pd
import numpy as np
from sklearn.preprocessing import StandardScaler
from sklearn.cluster import KMeans, AgglomerativeClustering
from sklearn.mixture import GaussianMixture
from sklearn.metrics import silhouette_score, davies_bouldin_score, calinski_harabasz_score
import warnings
import os

warnings.filterwarnings("ignore")

def get_feature_names(depth_type, model_name):
    """Returns the list of features based on depth type (Pos/Neg) and model (WINT/CAM22)."""
    if depth_type.lower() == 'neg':
        features = [
            'Neg_Depth',
            'logS_AttenuationRF_Neg',
            f'dVs{model_name}RF_Neg',
            'Negdep_Isostat_pressure',
            f'Temperature_N_{model_name}',
            f'T_N_solidus_norm_{model_name}'
        ]
    elif depth_type.lower() == 'pos':
        features = [
            'Pos_Depth',
            'logS_AttenuationRF_Pos',
            f'dVs{model_name}RF_Pos',
            'Posdep_Isostat_pressure',
            f'Temperature_P_{model_name}',
            f'T_P_solidus_norm_{model_name}'
        ]
    else:
        raise ValueError("depth_type must be 'neg' or 'pos'")
    return features

def load_and_preprocess(data_path, depth_type, model_name):
    df = pd.read_csv(data_path)
    features = get_feature_names(depth_type, model_name)
    
    # We only keep rows where all selected features are not NaN
    # This prevents artificial clusters forming from imputed missing values
    subset_df = df.dropna(subset=features).copy()
    
    # Extract features
    X = subset_df[features].values
    
    # Standardize
    scaler = StandardScaler()
    X_scaled = scaler.fit_transform(X)
    
    return subset_df, X_scaled, features

def run_clustering_experiments(data_path, depth_type, model_name, k_range=range(3, 11)):
    """Runs KMeans, GMM, and Agglomerative clustering for k_range."""
    subset_df, X_scaled, features = load_and_preprocess(data_path, depth_type, model_name)
    
    metrics_list = []
    
    # Add scaled features to the df for t-sne later
    for i, feature in enumerate(features):
        subset_df[f'{feature}_scaled'] = X_scaled[:, i]

    for k in k_range:
        # 1. K-Means
        kmeans = KMeans(n_clusters=k, random_state=42)
        kmeans_labels = kmeans.fit_predict(X_scaled)
        subset_df[f'KMeans_k{k}'] = kmeans_labels
        
        metrics_list.append({
            'Algorithm': 'KMeans',
            'k': k,
            'Silhouette': silhouette_score(X_scaled, kmeans_labels),
            'Davies_Bouldin': davies_bouldin_score(X_scaled, kmeans_labels),
            'Calinski_Harabasz': calinski_harabasz_score(X_scaled, kmeans_labels)
        })
        
        # 2. Gaussian Mixture Model
        gmm = GaussianMixture(n_components=k, random_state=42)
        gmm_labels = gmm.fit_predict(X_scaled)
        subset_df[f'GMM_k{k}'] = gmm_labels
        
        metrics_list.append({
            'Algorithm': 'GMM',
            'k': k,
            'Silhouette': silhouette_score(X_scaled, gmm_labels),
            'Davies_Bouldin': davies_bouldin_score(X_scaled, gmm_labels),
            'Calinski_Harabasz': calinski_harabasz_score(X_scaled, gmm_labels)
        })
        
        # 3. Agglomerative Clustering
        agglo = AgglomerativeClustering(n_clusters=k)
        agglo_labels = agglo.fit_predict(X_scaled)
        subset_df[f'Agglomerative_k{k}'] = agglo_labels
        
        metrics_list.append({
            'Algorithm': 'Agglomerative',
            'k': k,
            'Silhouette': silhouette_score(X_scaled, agglo_labels),
            'Davies_Bouldin': davies_bouldin_score(X_scaled, agglo_labels),
            'Calinski_Harabasz': calinski_harabasz_score(X_scaled, agglo_labels)
        })
        
    metrics_df = pd.DataFrame(metrics_list)
    return subset_df, metrics_df
