---
name: slurm-jobs
description: Inspect Slurm defaults and resource limits on scientific HPC clusters, then draft or submit single-node sbatch jobs and arrays of independent tasks. Covers non-interactive, non-MPI workloads.
---

# Slurm Jobs

## Choose the job shape

- Use one single-node `sbatch` job for one workload. Use an `sbatch` array for parallel runs of independent inputs or parameter sets. Each array task gets its own single-node allocation. A workload can use multiple CPUs within its node.
- If the user asks for MPI, stop and tell them to use a separate MPI workflow. Stop for interactive or multi-node workloads as well.

## Check the cluster and size the request

- Read [cluster inspection](references/cluster-inspection.md) before choosing resources. Establish the partition defaults, eligible node capacity, and applicable account and QoS limits where visible. Use a comparable previous run or a small pilot to size CPU, memory, and wall time. If cluster access is unavailable, state which assumptions still need checking.
- Use the default partition unless the user chooses a different one. Omit `--partition` for the default. If the default cannot meet a known workload requirement, pause and ask the user which partition to use.
- Request the smallest practical allocation. Use `--mem=<size>G` with at least `5G`. Ask the user to confirm the justification before requesting more than 6 CPUs or more than `40G` per job or array task.

## Write and submit

- Read [batch and array scripts](references/job-scripts.md) for directives and examples. Always include `--mail-type=ALL` and `--mail-user`. Ask for the address before writing the job script if the user has yet to supply one.
- Merge stdout and stderr into a hidden log alongside the script. Use `./.run_output_%j.log` for a batch job and `./.run_output_%A_%a.log` for an array. Submit from the script's directory so it is also the working directory.
- Run programs directly. Use a non-interactive `srun` job step, `--chdir`, or an in-script `cd` only when justified. If local SSD scratch would help, ask permission first and confirm that the job's `$TMPDIR` points to that SSD and is removed after the job. Keep logs and final results on persistent storage.
- Submit only when requested. Return after `sbatch` accepts the job and report the job ID and log location. If reviewing a pilot or test requires its results, ask the user to prompt again after it finishes.
