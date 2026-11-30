# cfndsl docker image

[![Publish Docker](https://github.com/pkumaschow/cfndsl/actions/workflows/docker-publish.yml/badge.svg)](https://github.com/pkumaschow/cfndsl/actions/workflows/docker-publish.yml)
[![Docker Pulls](https://img.shields.io/docker/pulls/pkumaschow/cfndsl)](https://hub.docker.com/r/pkumaschow/cfndsl)
[![Image Version](https://img.shields.io/docker/v/pkumaschow/cfndsl?sort=semver&label=image)](https://hub.docker.com/r/pkumaschow/cfndsl/tags)
[![Image Size](https://img.shields.io/docker/image-size/pkumaschow/cfndsl/latest?label=size)](https://hub.docker.com/r/pkumaschow/cfndsl/tags?name=latest)
[![cfndsl gem](https://img.shields.io/gem/v/cfndsl?label=cfndsl%20upstream)](https://rubygems.org/gems/cfndsl)
[![License](https://img.shields.io/github/license/pkumaschow/cfndsl)](LICENSE)
[![Scanned with Trivy](https://img.shields.io/badge/scanned%20with-Trivy-1904DA)](https://trivy.dev)
[![Scanned with Docker Scout](https://img.shields.io/badge/scanned%20with-Docker%20Scout-2496ED?logo=docker&logoColor=white)](https://docs.docker.com/scout/)


## pull it

```
docker pull pkumaschow/cfndsl
```

## build it

```
docker build -t cfndsl .
```

or:

```
make
```

## run it and get json

```
docker run -ti --rm -v `pwd`/templates/:/home/gocd/templates cfndsl test.rb
```

## run it and get pretty json

```
docker run -ti --rm -v `pwd`/templates/:/home/gocd/templates cfndsl -p test.rb
```

## run it and get yaml

```
docker run -ti --rm -v `pwd`/templates/:/home/gocd/templates cfndsl -f yaml test.rb
```

or if you built it as suggested above:

```
make test
```

or you specify a template:

```
template=test.rb make yaml
```

validate the outputted template

```
template=test.yaml make yaml > out.yml
template=out.yml make validate
```

## Make the command simpler

Create an alias in your .bashrc file

```
alias cfndsl='docker run -ti --rm -v `pwd`/:/home/gocd/templates pkumaschow/cfndsl'
```

Then if you have a template in your current directory you could simply execute.

```
cfndsl test.rb
cfndsl -p test.rb
cfndsl -f yaml test.rb
```

## get help

```
docker run -ti --rm cfndsl

Usage: cfndsl [options] FILE
    -o, --output FILE                Write output to file
    -y, --yaml FILE                  Import yaml file as local variables
    -j, --json FILE                  Import json file as local variables
    -p, --pretty                     Pretty-format output JSON
    -f, --format FORMAT              Specify the output format (JSON default)
    -D, --define "VARIABLE=VALUE"    Directly set local VARIABLE as VALUE
    -v, --verbose                    Turn on verbose ouptut
    -m, --disable-deep-merge         Disable deep merging of yaml
    -s, --specification-file FILE    Location of Cloudformation Resource Specification file
    -u [VERSION],                    Update the Resource Specification file to latest, or specific version
        --update-specification
    -g RESOURCE_TYPE,RESOURCE_LOGICAL_NAME,
        --generate                   Add resource type and logical name
    -a, --assetversion               Print out the specification version
    -l, --list                       List supported resources
    -h, --help                       Display this screen

```

Would you like to know more? [cfndsl](https://github.com/cfndsl/cfndsl)

They lie.. you can actually build cloudformation in yaml format...
