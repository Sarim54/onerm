ONE-REP MAX ESTIMATOR

Author: <Sarim Ahmad Siddiqui> (GitHub: Sarim54)
Course: Software Development & Operation, Constructor University

WHAT THIS PROJECT DOES

As someone who goes to the gym, I had the curiosity that if lets suppose I can do 12 reps on a lower weight, what is the highest weight I can do 1 repetition for. Thus I landed on this idea which takes 2 inputs one being the weight and the other being the reps on the lower weight and it returns back the highest weight you can do 1 repetition for.

It uses the Epley formula: 1RM = weight x (1 + reps / 30)

Example: 60 kg for 12 reps gives 60 x (1 + 12/30) = 60 x 1.4 = 84.0 kg.

HOW THE PROJECT IS BUILT

The same small C program is used in several ways:

1. The C program (onerm.c) does the calculation and checks the input.
2. Docker (Dockerfile) packages the program into a small container image.
3. Kubernetes (Job.yaml, CronJob.yaml) runs the container once, or on a schedule.
4. A website (index.html and server.py) lets you type the two numbers in a page and see the result.
5. GitHub Actions (the files in .github/workflows) builds and tests everything automatically on every push.

FILES

onerm.c - It is the C program which takes the 2 inputs of weight and reps and returns back the estimate.

Dockerfile - It uses a two-stage build. It compiles the C program in a gcc image, then copies only the finished program into an empty scratch image. It runs as a non-root user.

test.sh - Tests the Docker image with 4 good inputs and 4 bad inputs.

Job.yaml - Kubernetes Job that runs the calculation once (60 kg, 12 reps).

Job-bad.yaml - A Job with bad input (abc), to show that a failure is reported as failed.

CronJob.yaml - Kubernetes CronJob that runs the calculation on a schedule (Monday, Wednesday and Friday at 18:00).

server.py - It is a small Python web server. It runs the Docker image for each request and returns the result.

index.html - The web page with the two input boxes and a button.

test-web.sh - Tests the website: the page, the answers and the status codes (200, 400, 404).

.github/workflows/ci.yml - GitHub Actions: It checks the Dockerfile, builds and tests the image, runs the Kubernetes files, and publishes the image.

.github/workflows/ci-website.yml - GitHub Actions: It starts the server and runs the website tests.

.gitignore - They are the files Git should not upload (the compiled program, test output, Mac files).

README.md - This file.

HOW TO RUN IT

You need Docker Desktop (with Kubernetes turned on for the Kubernetes steps), Git and Python 3.

Build the image:

docker build -t onerm:1.0 .

Run it:

docker run --rm onerm:1.0 60 12

It prints: 60 kg x 12 reps -> estimated 1RM: 84.0 kg

Run the tests:

sh test.sh

Run the Kubernetes Job:

kubectl apply -f Job.yaml
kubectl logs job/onerm-job

Run the CronJob once by hand:

kubectl apply -f CronJob.yaml
kubectl create job onerm-manual --from=cronjob/onerm-cron
kubectl logs job/onerm-manual

Clean up afterwards:

kubectl delete -f Job.yaml -f Job-bad.yaml -f CronJob.yaml
kubectl delete job onerm-manual

Start the website:

python3 server.py

Then open http://127.0.0.1:8000 in a browser. To test it, start the server and run "sh test-web.sh" in a second terminal.

INPUT RULES

The C program rejects input that makes no sense.

If the weight or reps are not numbers (for example abc), it prints an error and exits with code 1.

If the weight is 0, negative or over 1000, or if the reps are below 1, above 30 or not a whole number (for example 2.5), it prints an error and exits with code 2.

With 1 rep, the answer is simply the weight itself. The Epley formula is only an estimate and is less accurate for high rep counts, which is why reps are limited to 30.

TESTING

test.sh runs the Docker image directly with 8 cases. A test passes when the program behaves as expected, including refusing bad input with the right exit code.

test-web.sh makes 8 requests to the running website and checks the text of the answer and the status code (200 for good input, 400 for bad input, 404 for an unknown page).

Both scripts exit with 0 if everything passed and 1 if something failed, so GitHub Actions can read the result.

GITHUB ACTIONS

ci.yml checks the Dockerfile with hadolint, builds the image, runs test.sh, runs the Kubernetes files in a temporary cluster, and publishes the image to ghcr.io (only on the main branch).

ci-website.yml builds the image, starts server.py, and runs test-web.sh.

INSPIRATION FROM THE EXAMPLE REPOSITORY

I followed the structure of the repository given by my professor.I based my files and the structure of the files on them.However, her idea was based on an exponent calculator while for my repository the idea is originally mine. The C program, the input checks, the test cases, the numbers in the Kubernetes files, the web page and this README were written for my own project.

USE OF AI

I had some experience with C,Docker,Kubernetes and very limited experience in shell scripting, python and HTML. Thus I used an AI(Claude) to help me in this project with the coding, debugging and also the structure of this readme file was given by claude.But the idea, inputs, example numbers and the text in the readme file were decided by me and I ran all of it on my computer, ensuring that everything was working. Anything I did not understand was first understood line by line through AI and only then it was executed. Any similiarity to other projects might come shared structure, not from copying any other students work.

LIMITS

The website only runs on my own computer (127.0.0.1), because it starts the Docker image for every request.

The Epley formula gives an estimate, not an exact value.