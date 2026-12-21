# Write and submit batch jobs

## Single-node batch job

Adapt the application command and illustrative resource values to the workload. Replace the documentation-only address with the address supplied by the user. Put every `#SBATCH` directive before the first shell command. Slurm reads the directives before the shell runs, so use literal values and Slurm filename patterns there.

```bash
#!/usr/bin/env bash
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=2
#SBATCH --mem=5G
#SBATCH --time=00:20:00
#SBATCH --mail-type=ALL
#SBATCH --mail-user=recipient@example.org
#SBATCH --output=./.run_output_%j.log
#SBATCH --error=./.run_output_%j.log

set -euo pipefail
exec ./analyze --threads "$SLURM_CPUS_PER_TASK" input.tsv result.tsv
```

`--mem` sets memory per node. Set the application's own thread or worker count within `SLURM_CPUS_PER_TASK` and account for any nested parallelism. Check relevant `SBATCH_*` variables and command-line flags for overrides, but never read, `source`, or copy a `.env` or similar secrets file to find them; ask the user instead. Environment options override script directives, and command-line options override both. When relying on the cluster default, omit `--partition` and ensure `SBATCH_PARTITION` is unset for the submission.

Submit from the directory containing the script. Slurm resolves the relative log paths against the job's working directory, which defaults to the submission directory. Slurm's directory override is `--chdir`. If a justified override is necessary, use literal absolute log paths in the script's directory.

[SchedMD sbatch](https://slurm.schedmd.com/sbatch.html) · [CPU management](https://slurm.schedmd.com/cpu_management.html)

## Array of independent tasks

Keep the single-node resource and email directives. Replace the two log directives and add the array range. This example maps indices 1 through 3 to numbered inputs and limits concurrent tasks to 2.

```bash
#SBATCH --array=1-3%2
#SBATCH --output=./.run_output_%A_%a.log
#SBATCH --error=./.run_output_%A_%a.log
```

Replace the batch application command with a task-specific command. Map indices to inputs deterministically and give each task a distinct result path. If multiple submissions may overlap, give them separate result paths as well.

```bash
task_id=$SLURM_ARRAY_TASK_ID
exec ./analyze --threads "$SLURM_CPUS_PER_TASK" \
  "inputs/sample-${task_id}.tsv" "result-${SLURM_ARRAY_JOB_ID}_${task_id}.tsv"
```

`%A` is the parent array job ID and `%a` is the task index. CPU and memory apply to each task. Choose the concurrency cap where useful based on cluster limits and shared I/O. With `--mail-type=ALL`, begin, end, fail, and requeue notices are at array level unless `ARRAY_TASKS` is also requested.

[SchedMD job arrays](https://slurm.schedmd.com/job_array.html) · [sbatch email options](https://slurm.schedmd.com/sbatch.html#OPT_mail-type)

## Local SSD scratch

Use the job's `$TMPDIR` as the candidate for temporary node-local SSD space. Before relying on it, get the user's permission and confirm its location and cleanup behavior on that cluster. A `sinfo` temporary disk figure alone cannot establish either. In the job, check that `$TMPDIR` is set and writable and that `df -h "$TMPDIR"` shows enough space. Use a task-specific directory, stage inputs as needed, and copy required outputs to persistent storage before the job ends. Keep the Slurm log paths in the script directory.

[SchedMD node storage configuration](https://slurm.schedmd.com/slurm.conf.html#OPT_TmpDisk)

## Check and hand back

- Run `bash -n job.sbatch` for a shell syntax check. When useful and supported, run `sbatch --test-only job.sbatch` from the submission directory for a scheduler-side check without queueing the job. It cannot verify that the application runs successfully.
- When asked to submit, run `sbatch --parsable job.sbatch` and record the job ID. The output may also include a semicolon-separated cluster name. A successful submission confirms acceptance into the queue. Report the job ID and the expected log path or array log pattern without using `--wait` or polling for completion.
- If the user asks for a later status check, use `squeue -j "$job_id"` for active jobs and `sacct -j "$job_id"` for recorded results.

[SchedMD sbatch](https://slurm.schedmd.com/sbatch.html) · [squeue](https://slurm.schedmd.com/squeue.html) · [sacct](https://slurm.schedmd.com/sacct.html)
