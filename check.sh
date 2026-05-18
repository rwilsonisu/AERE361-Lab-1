#!/bin/bash

message=""

git update-index --refresh

if [ $(git symbolic-ref --short HEAD) = 'develop' ];
then
    on_dev="Yes"
else
    on_dev="No"
    message="$message Make sure you are committing onto a branch named 'develop'\n"
fi

num_untrack=`git status --porcelain 2>/dev/null| grep "^??" | wc -l`
if [ $num_untrack -gt 0 ];
then
    message="$message Make sure all files you want to submit are added and committed to git\n"
fi
# This is a problem section
#git diff is returning an exit code of 0, but the script is not picking that up
git diff --cached --quiet
if [ $? -ne 0 ];
then
#If the exit code is not equal to zero, then the git diff failed.
    dirty="Yes"
    message="$message Some modifications to tracked files have not been committed\n"
else
#If the exit code IS zero, then the git diff shows no issue.
    dirty="No"
fi

remote_status=$(git push -n --porcelain origin develop)
if [[ $remote_status = *"[up to date]"* ]];
then
    remote_utd="Yes"
else
    remote_utd="No"
    message="$message You have commits that are no pushed to github, please push\n"
fi

# check for git.md file in the markdown directory
if [ -e markdown/git.md ];
then
    gitmd=" Yes  "
else
    gitmd=" No "
    message="$message Can't find \"git.md\" file, check spelling and location\n"
fi

# check for changes in learnlatex.tex file
if git diff --quiet -- report\learnlatex.tex;
then
    learn="  No  "
    message="$message No edits detected in \"learnlatex.tex\", please verify changes have been made\n"
else
    learn="Yes"
fi

    
if [ -e latest-file.info ];
then
    ex1="Yes "
else
    ex1=" No "
    message="$message Can't find file for exercise 1, check spelling and location\n"
fi

if [ -e count.info ];
then
    ex2="Yes "
else
    ex2=" No "
    message="$message Can't find file for exercise 2, check spelling and location\n"
fi

if [ -e ls.info ];
then
    ex3="Yes "
else
    ex3=" No "
    message="$message Can't find file for exercise 3, check spelling and location\n"
fi

if [ -e has_README.info ];
then
    ex4="Yes "
else
    ex4=" No "
    message="$message Can't find file for exercise 4, check spelling and location\n"
fi

if [ -e taskmanager.info ];
then
    ex5="Yes "
else
    ex5=" No "
    message="$message Can't find file for exercise 5, check spelling and location\n"
fi

if [ -e report/main.tex ];
then
    exr="Yes "
    pdflatex -halt-on-error -interaction=batchmode report/main.tex -output-directory=/dev/null &>/dev/null
    if [ $? -ne 0 ];
    then
        exr_value="Latex Build Failure - check main.tex!"
        message="$message Report failed to build!\n"
    else
        exr_value="Latex Built Successfully"
    fi
else
    exr=" No "
    message="$message Can't find file for the report, check spelling and location\n"
fi

if [ -e report/learnlatex.tex ];
then
    exr_lat="Yes "
    pdflatex -halt-on-error -interaction=batchmode report/learnlatex.tex -output-directory=/dev/null &>/dev/null
    if [ $? -ne 0 ];
    then
        exr_lat_value="Latex Build Failure - check learnlatex.tex!"
        message="$message Report failed to build!\n"
    else
        exr_lat_value="Latex Built Successfully"
    fi
else
    exr_lat=" No "
    message="$message Can't find file for the learnlatex report, check spelling and location\n"
fi

lab_url=$(git remote get-url origin | cut -d'/' -f 5)
lab_url=${lab_url:0:-4}

read -p 'Paste Token again: ' token
# Get the number of open pull requests via Github's REST API
PR_jason=$(curl -s -L \
  -H "Accept: application/vnd.github+json" \
  -H "Authorization: Bearer $token" \
  -H "X-GitHub-Api-Version: 2022-11-28" \
  https://api.github.com/repos/AERE-361/$lab_url/pulls)

#PR_jason=$(curl -s -H"Accept: application/vnd.github+json" -H " X-Github-API-Version: 2022-11-28"  "https://api.github.com/repos/AERE-361/$lab_url/pulls")
open_PRs=$(echo "$PR_jason" | grep -o "\"state\": \"open\"" | wc -l)
if [ $open_PRs -ne "1" ];
then
    message="$message Incorrect number of open Pull Requests \n"
    pr="Not open"
else
    pr="open"
fi

printf "|----------------------------------------------------\n"
printf "| Aer E 3610: Lab 1 Submission Assistant\n"
printf "|----------------------------------------------------\n"
printf "| On Develop Branch?  | $on_dev\n"
printf "| Untracked Files?    | $num_untrack \n"
printf "| Uncommitted changes?| $dirty \n"
printf "| Remote up-to-date?  | $remote_utd \n"
printf "|----------------------------------------------------\n"
printf "|----------------------------------------------------\n"
printf "|    Ex. #    |  Found?  | Value (if applicable)\n"
printf "|-------------|----------|---------------------------\n"
printf "|   git.md    |  $gitmd  | \n"             
printf "| learnlatex  |  $learn  | $exr_lat_value \n"
printf "|      1      |   $ex1   | \n"
printf "|      2      |   $ex2   | \n"
printf "|      3      |   $ex3   | \n"
printf "|      4      |   $ex4   | \n"
printf "|      5      |   $ex5   | \n"
printf "|    Rprt.    |   $exr   | $exr_value \n"
printf "|----------------------------------------------------\n"
printf "|     PR?     | $pr \n"
printf "\n\n\n$message"
