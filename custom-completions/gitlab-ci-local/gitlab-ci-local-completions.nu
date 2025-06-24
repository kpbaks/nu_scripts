def "nu-complete gitlab-ci-local jobs" []  {

	# TODO: assign a unique color to each stage
	# let stages = nu-complete gitlab-ci-local stages
	^gitlab-ci-local --list-json --json-schema-validation=false
	| complete
	| get stdout
	| from json
	| each {|job|
		{
			value: $job.name
			description: $"stage: ($job.stage) ($job.description)"
			style: {fg: red}
		}
	}
}

def "nu-complete gitlab-ci-local stages" []: nothing -> table  {
	const default_pipeline_stages = [.pre build test deploy .port]
	let jobs = nu-complete gitlab-ci-local jobs | histogram value
	# NOTE: We only show stages with 1 or more jobs, as `gitlab-ci-local --stage <stage-with-no-job>` is a bad experience
	^gitlab-ci-local --list-json --json-schema-validation=false
	| complete
	| get stdout
	| from json
	| group-by stage
	| items {|stage, jobs|
		let style = if ($stage in $default_pipeline_stages) {
			{}
		} else {
			{fg: blue}
		}
		let n = $jobs | length
		let noun = if $n > 1 { "jobs" } else { "job" }
		{value: $stage, description: $"($n) ($noun): ($jobs.name | str join ',')", style: $style}
	}
}

def "nu-complete gitlab-ci-local pull-policies" []  { [always if-not-present] }

def "nu-complete gitlab-ci-local machine-types" [] { [saas-linux-small saas-linux-medium saas-linux-large saas-linux-xlarge saas-linux-2xlarge] }

def "nu-complete gitlab-ci-local container-executables" []  { [docker podman] | where { which $in | is-not-empty } }

# Based on `gitlab-ci-local --version` == 4.60.1
export extern gitlab-ci-local [
	--help # Show help
	--version # Show version number
	--manual: string # One or more manual jobs to run during a pipeline
	--list # List job information, when:never excluded
	--list-all # List job information, when:never included
	--list-json # List job information in json format, when:never included
	--list-csv # List job information in csv format, when:never included
	--list-csv-all # List job information in csv format, when:never included
	--preview # Print YML with defaults, includes, extends and reference's expanded
	--cwd: string # Path to a current working directory
	--variables-file: string # Path to the project file variables [default: ".gitlab-ci-local-variables.yml"]
	--completion # Generate tab completion script
	--evaluate-rule-changes # Whether to evaluate rule:changes. If set to false, rules:changes will always evaluate to true
	--needs # Run needed jobs, when executing specific jobs
	--only-needs # Run needed jobs, except the specified jobs themselves

	--stage: string@"nu-complete gitlab-ci-local stages" # Run all jobs in a specific stage
	--variable: string # Add variable to all executed jobs (--variable HELLO=world)
	--unset-variable: string # Unsets a variable (--unset-variable HELLO)
	--remote-variables: string # Fetch variables file from remote location
	--state-dir: string # Location of the .gitlab-ci-local state dir, relative to cwd, eg. (symfony/.gitlab-ci-local/)
	--file: string # Location of the .gitlab-ci.yml, relative to cwd, eg. (gitlab/.gitlab-ci.yml)
	--home: string # Location of the HOME .gitlab-ci-local folder ($HOME/.gitlab-ci-local/variables.yml)
	--shell-isolation # Enable artifact isolation for shell-executor jobs
	# TODO: highlight this in red
	--force-shell-executor # Forces all jobs to be executed using the shell executor. (Only use this option for trusted job)
	--shell-executor-no-image # Use shell executor when no image is specified
	--default-image: string # When using --shell-executor-no-image=false which image to be used for the container. Defaults to docker.io/ruby:3.1 if not set
	--helper-image: string # When using --shell-executor-no-image=false which image to be used for the utils container. Defaults to docker.io/firecow/gitlab-ci-local-util:latest if not set
	--mount-cache # Enable docker mount based caching
	--umask # Sets docker user to 0:0
	--userns: string # Set docker executor userns option
	--privileged # Set docker executor to privileged mode
	--ulimit: int # Set docker executor ulimit
	# TODO: generate list of networks available
	--network: string # Add networks to docker executor
	# TODO: generate list of volumes available
	--volume: string # Add volumes to docker executor
	--extra-host: string # Add extra docker host entries
	--pull-policy: string@"nu-complete gitlab-ci-local pull-policies" # Set image pull-policy
	--fetch-includes  # Fetch all external includes one more time
	--maximum-includes: int  # The maximum number of includes
	--artifacts-to-source # Copy the generated artifacts into cwd

	--cleanup # Remove docker resources after they've been used
	--quiet # Suppress all job output
	--timestamps # Show timestamps and job duration in the logs

	--max-job-name-padding: int # Maximum padding for job name (use <= 0 for no padding)
	--json-schema-validation # Whether to enable json schema validation [default: true]
	--concurrency: int # Limit the number of jobs that run simultaneously
	--container-executable: string@"nu-complete gitlab-ci-local container-executables" # Container engine
	--container-emulate: string@"nu-complete gitlab-ci-local machine-types" # The name, without the architecture, of a gitlab hosted runner to emulate
	--color # Enables color [default: true]

	...job: string@"nu-complete gitlab-ci-local jobs"
]
