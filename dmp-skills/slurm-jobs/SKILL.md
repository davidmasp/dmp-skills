---
name: slurm-jobs
description: Inspect Slurm defaults and resource limits on scientific HPC clusters, then draft or submit single-node sbatch jobs and arrays of independent tasks. Use when the user wants to run, size, write, or submit a batch job on a Slurm cluster (sbatch, job arrays, partitions, QoS, sinfo/scontrol checks). Covers non-interactive, non-MPI workloads.
---

# Slurm Jobs

## Protect remote secrets

- Never read, print, `cat`, `grep`, `source`, or copy any `.env` file or similar secrets file (credentials, tokens, keys) on a remote server or HPC cluster. If a value from one is needed, stop and ask the user for it.

## Choose the job shape

- Use one single-node `sbatch` job for one workload or script. Use an `sbatch` array for parallel runs of independent inputs or parameter sets. Each array task gets its own single-node allocation. A workload can use multiple CPUs within its node.
- If a project, analysis or processing pipeline needs multiple steps, distinguish between the ones that need to be done sequentially and the ones that can be done in parallel.
  - For parallel jobs, prefer an sbatch array. If the tasks can be done in parallel but there is no obvious way to structure the parallelization, then revert to a sequential approach.
    - e.g. if I have to run the same script for 10 files with the same format and everything, run in parallel. If I have to build an index from the FASTA and another one from the GTF, prefer running them sequentially even though they could run in parallel.
  - For sequential jobs, prefer a single sbatch script that contains multiple steps.
- If the user asks for MPI, stop and tell them to use a separate MPI workflow. Stop for interactive or multi-node workloads as well.

## Check the cluster and size the request

- Read [cluster inspection](references/cluster-inspection.md) before choosing resources. Establish the partition defaults, eligible node capacity, and applicable account and QoS limits where visible. Use a comparable previous run or a small pilot to size CPU, memory, and wall time. If cluster access is unavailable, state which assumptions still need checking.
- Use the default partition unless the user chooses a different one. Omit `--partition` for the default. If the default cannot meet a known workload requirement, pause and ask the user which partition to use.
- Request the smallest practical allocation. Use `--mem=<size>G` with at least `5G`. Ask the user to confirm the justification before requesting more than 6 CPUs or more than `40G` per job or array task.

## Write and submit

- Read [batch and array scripts](references/job-scripts.md) for directives and examples. Always include `--mail-type=ALL` and `--mail-user`. Ask for the address before writing the job script if the user has yet to supply one.
- Merge stdout and stderr into a hidden log alongside the script. Use `./.run_output_%j.log` for a batch job and `./.run_output_%A_%a.log` for an array. Submit from the script's directory so it is also the working directory.
- Run programs/jobs directly from the current directory. Only when justified and with the user's explicit permission, you can use a non-interactive `srun` job step, `--chdir`, or an in-script `cd`.
- If local SSD scratch would help (aka faster local disk), ask the user for permission. Assume that the job's `$TMPDIR` variable points to that SSD mount point and the data there is removed after the job. Keep logs and final results on persistent storage always.
- You can submit jobs but favour creating reproducible launch recipes in a Justfile. Return to the user after `sbatch` accepts the job and report the job ID and log location, do not wait for job. If reviewing a pilot or test requires its results, ask the user to prompt again after it finishes. If you run a job always tell the user with the job(s) information.
- If you run `sbatch --test-only` to verify your changes, report the time estimate to the user (use now if the difference is smaller than 30 seconds).
