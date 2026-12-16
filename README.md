# Ça Flingue

## DEV DEBUG ET TESTS

Pour pouvoir tester le projet il faut:
* Créer 3 instances
  * 2 clients
    * un des client doit avoir `-- --fake-auth` dans 'Launch Arguments' pour pouvoir travailler avec deux clients sur le même compte Steam
  * 1 server
    * ajouter `-- --server` dans 'Launch Arguments' pour dire que c'est le server **Obligatoire**
    * ajouter à la ligne du dessus `--allow-fake-auth` pour travailler avec plusieurs instances d'un même compte Steam
* Créer un fichier à la root du projet appelé `steam_appid.txt` contenant `480`
* Steam doit être lancé (les clients seront basé sur vous)

(n'oubliez pas d'utiliser les fonctions de debug svp)
