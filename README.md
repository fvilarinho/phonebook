Getting Started
---------------

### Introduction
This is a demo project for education/training purposes of software development, Cloud Computing and DevOps.

### Software Requirements
- [`Java JDK 17.x or later`](https://www.oracle.com/java/technologies/javase/jdk21-archive-downloads.html) - Programming language.
- [`gradle 9.x`](https://gradle.org/) - Automation/Build tool.
- [`docker 27.x or later`](https://www.docker.com) - Containerization tool.
- [`terraform 1.16.x or later`](https://developer.hashicorp.com/terraform) - IaC tool.
- [`snyk 1.1309.x or later`](https://snyk.io/) - Snyk platform command line tool. Used for SAST. 
- [`curl 8.23.x or later`](https://curl.se/) - Command line tool used for transfer data using HTTP/HTTPs protocol.
- [`jq 1.7.x or later`](https://jqlang.org/) - Command line tool used for JSON parsing.
- [`openssl 3.6.x or later`](https://www.openssl.org/) - Library used to generate/manage TLS certificates.
- [`htpasswd in apache2-utils 2.4.x or later`](https://httpd.apache.org/docs/trunk/programs/htpasswd.html) - Command line tool to manage HTTP basic authentication.

### SaaS/Cloud Requirements
- [`Github account`](https://github.com) - Git platform used for CI/CD, versionning and packaging.
- [`Sonarcloud account`](https://sonarcloud.io) - Code quality platform.
- [`Snyk account`](https://snyk.io) - SAST platform.
- [`Cloudflare account`](https://www.cloudflare.com) - CDN platform (For this project I'm using only the authoritative 
DNS service).
- [`Linode account`](https://cloud.linode.com) - Cloud provider (In future version, this project will support other CSPs like AWS, Azure and GCP). Used to provision the required resources.
- [`Slack account`](https://slack.com) - Communication platform. Used to notify the user if the pipeline was executed
successfully or not.

To build/test:
- Execute `./build.sh` or `./test.sh` to start the compile of the source code and execute the unit tests.

To do code/libraries/package analysis:
- Execute `./codeAnalysis.sh`, `./librariesAnalysis.sh` or `./packageAnalysis.sh` to start the SAST checks.

To package/publish:
- Execute `./package.sh` or `./publish.sh` to containerize the built application and publish it to the repository.

To run Locally:
- Execute `./start.sh` and then open the URL: http://localhost in the browser. Execute `./stop.sh` to shutdown the
application

To run in the Cloud:
- Execute `./deploy.sh` to start the provisioning of the resources. After it completes, open the URL: [http|https]://[frontend-host.frontend-domain] in
the browser. Execute `./destroy.sh` to deprovision the resources.

Checkout `.github/workflows/*.yaml` to see the steps above defined in the pipelines.

### Settings

`build.json` - Defines the build attributes (name and version).
`secrets.json` - Defines the secrets used for the above scripts. Create yours using secrets.json.template.

### Application Components
- **Frontend**: It contains the UI of the application. It runs [`NGINX 1.29.x or later`](https://nginx.org/)
- **Backend**: It contains the backend with all business logic of the application. It runs [`Spring Boot 4.1.x or later`](https://spring.io/projects/spring-boot)
- **Database**: It contains the database to store the application data. It runs [`MongoDB 7.x or later`](https://www.mongodb.com/)

All components are containerized. (Please check the files `docker-compose.yaml`, `Dockerfile.*` and `iac/*.tf` for more 
details).

### Important notes
It's not a good practice to commit any sensitive data in the repository so...

**DON'T EXPOSE OR COMMIT ANY SENSITIVE DATA IN THE PROJECT.**

### Contact
**Website:**
- https://vilanet.sh

**LinkedIn:**
- https://www.linkedin.com/in/fvilarinho

**e-Mail:**
- fvilarinho@gmail.com
- fvilarinho@outlook.com
- me@vila.net.br

and that's all! Have fun!