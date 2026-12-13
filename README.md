# HelpDesk - TP3 AWS (Auto Scaling + CI/CD)

Application Flask HelpDesk deployee par CodePipeline (GitHub -> CodeBuild -> CodeDeploy)
sur les instances de l'Auto Scaling Group ASG-HELPDESK, derriere l'ALB ALB-HELPDESK.

- appspec.yml : etapes CodeDeploy (stop, install, start, validate)
- buildspec.yml : controles CodeBuild et creation de l'artefact
- scripts/ : scripts de cycle de vie CodeDeploy
- deploy/ : service systemd et configuration Nginx
- user-data.sh : User Data du Launch Template (installe l'agent CodeDeploy)

Les secrets (DATABASE_URL, SECRET_KEY) ne sont pas dans le depot : ils sont lus
au deploiement dans SSM Parameter Store (/helpdesk/DATABASE_URL, /helpdesk/SECRET_KEY).
