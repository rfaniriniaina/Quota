Initialiser des quotas sur /data et /home1
Puis, définir des quotas pour tous les utilisateurs et groupes dont l'UID/GID est compris entre 1000 et 65534

Verifie apres les dépassements de blocs sur /home1 et d'inodes sur /data
Et génère un rapport pour les utilisateurs et groupes concernés

Ensuite, envoie d'un mail journalier du rapport et mis a jour du script une fois par semaine
Et evite les doublons grace à la fonction exec_cron
