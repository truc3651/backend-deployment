resource "kubernetes_manifest" "argocd_app_backend_graph_projector" {
  manifest = {
    apiVersion = "argoproj.io/v1alpha1"
    kind       = "Application"
    metadata = {
      name      = "backend-graph-projector-${var.environment}"
      namespace = "argocd"
    }
    spec = {
      project = "default"
      source = {
        repoURL        = var.git_repo_url
        targetRevision = var.git_target_revision
        path           = "apps/backend-graph-projector/overlays/${var.environment}"
      }
      destination = {
        server    = "https://kubernetes.default.svc"
        namespace = var.environment
      }
      syncPolicy = {
        automated = {
          prune    = true    # DELETE a manifest from git, ArgoCD deletes the resource from the cluster too
          selfHeal = true    # If someone manually changes a resource in the cluster, ArgoCD reverts it to match git
        }
        syncOptions = [
          "CreateNamespace=false"  # ArgoCD won't create the namespace — Terraform already creates it
        ]
      }
    }
  }
}
