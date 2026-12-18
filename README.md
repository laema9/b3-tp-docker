# b3-tp-docker

## Niveau 1 : 

![alt text](images/niveau1.png)

1. Créer un réseau Docker dédié : 

![alt text](images/image_network.png)

2. Lancer MySQL (volume + mot de passe) : 

- Création du volume : 

![alt text](images/image_volume.png)

- Lancement de la base MySQL avec ce volume et mot de passe : 

![alt text](images/image_runmysql.png)

(Je rajoute dès maintenant le network, le nom de la base pour wordpress, le nom utilisateur et son mot de passe pour utiliser le même par la suite).


3. Lancer WordPress sur le même réseau avec son propre volume + le port 3000 ouvert / Connecter WordPress à MySQL via le réseau :

- Je run Wordpress, en précisant bien le même nom de réseau (app) et le nom de la base mysql (db). Je précise également le wp user, ainsi que son mot de passe utilisé par la base SQL, qui permettent au Wordpress de s'y connecter. Sans oublier le volume dédié à Wordpress (wpdata) (qui permet la persistance).

![alt text](images/image_wordpress1.png)

- Ici, j'avais oublié de préciser le port 3000. Je l'ai donc re-précisé (mappé côté hôte). 
J'avais également fais l'erreur de mettre le même volume pour la base et pour wordpress, ce qui créer un conflit. J'ai donc supprimé le container, et je l'ai recréé avec un volume dédié pour wordpress : 

![alt text](images/image_wordpress2.png)


5. Ouvrir et installer WordPress : 

- Maintenant, je me connecte à l'ip de la VM avec le port 3000, ce qui nous amène sur la page d'installation par défaut Wordpress :

![alt text](images/image_wpdefault.png)

6. Créer un article Wordpress / test suppression : 

- Après avoir installé Wordpress, je publie un article : 

![alt text](images/image_article.png)


- J'arrête puis je supprime le conteneur, je le relance, et je vérifie que l'article est toujours sur le wp : 

![alt text](images/image_rmstop.png)

![alt text](images/image_wprelance.png)

- Après reconnexion (session expiré), l'article est bien toujours présent : 

![alt text](images/image_article_toujours_present.png)

## Niveau 2 : 

![alt text](images/niveau2.png)

Dans un premier temps, je créer un .env, ou je vais stocker mes différents secrets  : 
Je référence dans un premier temps les secrets dont j'aurais besoin. 
- MYSQL_ROOT_PASSWORD
- MYSQL_DATABASE
- MYSQL_USER
- MYSQL_PASSWORD
- WORDPRESS_DB_USER 
- WORDPRESS_DB_PASSWORD
- WORDPRESS_DB_NAME

Voici à quoi ressemble mon .env final : 

![alt text](images/image_env.png)

1. Créer un Dockerfile basé sur l'image WordPress : 

- Voici la base du Dockerfile :

![alt text](images/image_dockerfile.png)

- Maintenant, je le lance en utilisant la restart policy, et la limitation des ressources mémoire à 512mo. Sans oublier le .env : 

![alt text](images/image_runetape2.png)

- Et je vérifie que le container est bien up : 

- On constate qu'il est bien en "healthy" avec docker ps : 

![alt text](images/image_dockerps.png)

- On vérifie que la limite de 512mb s'est bien appliquée avec docker stats --no-stream wordpress  : 

![alt text](images/image_limit512.png)

- Et pour finir on inspecte le réseau que l'on a créé auparavant avec docker network inspect app : 

![alt text](images/image_networkinspect.png)

- On peut également vérifier que le wordpress est bien accessible : 

![alt text](images/image_wpup2.png)

## Niveau 3 : 

![alt text](images/niveau3.png)

Pour finir, on va concevoir un compose.yml, avec l'ensemble de la stack, en rajoutant un phpMyAdmin. 
Je commence par décrire mes besoins : 

- Utilisation du Network "app" 
- Volumes dédiés pour MySQL, Wordpress, phpMyAdmin
- Port 3000 pour Wordpress, Port 8081 pour phpMyAdmin
- Ensemble des secrets dans mon .env 
- Limitation des ressources mémoire à 512mb pour Wordpress
- Restart policy et Healthcheck

Je créer le compose.yml qui build l'ensemble de la stack :

![alt text](images/image_compose.png)

- Je le lance avec docker compose up -d, et je vérifie que tout les containers sont bien up et fonctionnels : 

![alt text](images/image_dockercomposeup.png)

- Le wordpress est bien accessible : 

![alt text](images/image_wpup3.png)

- Et le phpmyadmin également sur le port 8081 : 

![alt text](images/image_phpmyadmin.png)

On peut correctement s'y connecter avec les identifiants renseignés dans le .env. (ceux de la bdd MySQL)


Maintenant, je vais docker compose down, puis le relancer afin de tester la persistance. Je publie un article dans un premier temps : 

![alt text](images/image_testpersistance2.png)

Le docker compose down puis le docker compose up -d : 

![alt text](images/image_dockerupdown.png)

J'ai d'ailleurs constaté une erreur que j'avais commise sur le volume de persistance. Vu que j'avais renseigné un chemin personnalisé pour Wordpress (/var/lib/wp), la persistance fonctionnait mais le problème est que par défaut, wordpress enregistre ses images dans /var/www/html/wp-content/uploads. Ce chemin n'était pas persisté, donc les articles sont persistés, mais pas les images.
Pour corriger ceci il aurait fallu modifier le chemin du volume pour /var/www/html. Afin que l'ensemble du répertoire soit persisté. 

![alt text](images/image_imagenonpersistes.png)


Je vérifie maintenant que le port de MySQL n'est pas visible sur mon hôte : 

![alt text](images/image_port3306hide.png)