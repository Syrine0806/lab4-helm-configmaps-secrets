# Lab 4 — Manipulation des ConfigMaps et Secrets avec Helm

**Réalisé par : Syrine Guesmi**

Charte Helm `tp-config` qui crée une **ConfigMap** et un **Secret**, puis les injecte dans des Pods de trois façons :
variables d'environnement, volume monté et arguments de commande.

📄 **Compte rendu complet (avec captures d'écran) :** [docs/Compte-Rendu-Lab4-Syrine-Guesmi.pdf](docs/Compte-Rendu-Lab4-Syrine-Guesmi.pdf)

## Structure

```
tp-config/
├── Chart.yaml
├── values.yaml                    # configuration non sensible (aucun secret)
├── values-secret.example.yaml     # modèle pour les identifiants
├── values.schema.json             # validation des valeurs
└── templates/
    ├── _helpers.tpl               # noms, labels, annotations checksum
    ├── configmap.yaml
    ├── secret.yaml
    ├── deployment-env.yaml        # méthode 1 : variables d'environnement
    ├── deployment-volume.yaml     # méthode 2 : volume mount
    ├── deployment-args.yaml       # méthode 3 : arguments de commande
    ├── NOTES.txt
    └── tests/test-config.yaml     # helm test
docs/
├── Compte-Rendu-Lab4-Syrine-Guesmi.pdf
└── screenshots/
```

## Utilisation

```bash
# 1. Identifiants locaux (fichier ignoré par Git)
cp tp-config/values-secret.example.yaml tp-config/values-secret.yaml
#    -> renseigner username / password (TP : admin / supersecret)

# 2. Vérifier et installer
helm lint ./tp-config -f tp-config/values-secret.yaml --strict
helm install tp-config ./tp-config -f tp-config/values-secret.yaml --wait

# 3. Tester
kubectl get pods
kubectl logs -l app=env-demo      # USER=admin, PASS=supersecret, COLOR=yellow
kubectl logs -l app=volume-demo   # contenu de app.properties
kubectl logs -l app=args-demo     # Running with user=admin and color=yellow
helm test tp-config --logs

# 4. Décoder une valeur du Secret
kubectl get secret tp-config-secret -o jsonpath='{.data.username}' | base64 --decode

# 5. Nettoyer
helm uninstall tp-config
```

## Bonnes pratiques appliquées

| Bonne pratique | Mise en œuvre |
|---|---|
| Pas de secret dans Git | Identifiants dans `values-secret.yaml` (git-ignoré + `.helmignore`), modèle versionné |
| Échec rapide | `required` : l'installation échoue si un identifiant manque |
| Validation | `values.schema.json` |
| Labels standard | `app.kubernetes.io/*` via `_helpers.tpl` |
| Redéploiement auto | Annotations `checksum/config` et `checksum/secret` |
| Image figée | `busybox:1.37.0` (pas de `latest`) |
| Sécurité des Pods | non-root, `readOnlyRootFilesystem`, `drop: ALL`, seccomp `RuntimeDefault`, pas de token SA |
| Volumes | `readOnly: true`, Secret en `0440` |
| Ressources | `requests` / `limits` sur chaque conteneur |
| Arrêt propre | `trap 'exit 0' TERM` |
| Tests | `helm test` |

## Résumé des 3 méthodes

| Méthode | Injection via | Cas d'usage |
|---|---|---|
| **Env var** | `valueFrom.configMapKeyRef` / `secretKeyRef` | Variables simples, configs non sensibles |
| **Volume mount** | `volumeMounts` + `configMap` / `secret` | Fichiers complets (config.properties, certificats…) |
| **Args** | `command` + `args` + volumes | Scripts shell, logs, dynamique |

## Aperçu

| Variables d'environnement | Volume mount | Arguments |
|---|---|---|
| ![env](docs/screenshots/08-logs-env.png) | ![volume](docs/screenshots/09-logs-volume.png) | ![args](docs/screenshots/10-logs-args.png) |

Environnement : kind 0.33 (Kubernetes v1.37.0), Helm v4.3.2, kubectl v1.37.3.
