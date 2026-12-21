# Inspect the target cluster

Run these read-only commands in the intended Slurm environment. Check `sbatch --version` and the cluster's local man pages if its version differs from the online manuals. Use the site guide or ask for command output when access is unavailable. Never read, print, `cat`, `grep`, `source`, or copy a `.env` or similar secrets file on the cluster; ask the user for any value you need from one.

## Partition defaults and node capacity

```bash
sinfo -o '%P %a %L %l'
scontrol show partition
```

`sinfo` marks the default partition with `*` in `%P`. `%a` shows its availability, `%L` its default wall time, and `%l` its maximum wall time. Confirm the default with `Default=YES` in `scontrol`. For the intended partition, check `State`, `DefaultTime`, `MaxTime`, `MinNodes`, `MaxNodes`, and `MaxCPUsPerNode`. Review `AllowAccounts`, `AllowQos`, and related restrictions if eligibility is unclear. If `DefaultTime` is unset, the applicable time limit can come from the partition, QoS, or association.

Once `partition` holds the verified partition name, look for a node configuration that can meet the whole request.

```bash
sinfo -N -e -p "$partition" -o '%N %t %c %m %d %G'
scontrol show config | grep -E '^[[:space:]]*(ClusterName|DefMemPer(CPU|Node)|MaxMemPer(CPU|Node)|MaxArraySize|SchedulerParameters|JobSubmitPlugins)[[:space:]]*='
```

`sinfo` shows the node name and state, CPUs, configured memory and temporary disk in MiB, and generic resources such as GPUs, in that order. On a heterogeneous partition, check CPU, memory, and any required device together on the same eligible node. Compare node capacity with the partition's `DefMemPerCPU` or `DefMemPerNode` and `MaxMemPerCPU` or `MaxMemPerNode`. Use the cluster-wide settings where the partition has no override. Check `MaxArraySize` for the index ceiling (`MaxArraySize - 1`) and `max_array_tasks` in `SchedulerParameters` for a separate count limit, if set.

[SchedMD sinfo](https://slurm.schedmd.com/sinfo.html) · [scontrol](https://slurm.schedmd.com/scontrol.html) · [slurm.conf](https://slurm.schedmd.com/slurm.conf.html)

## Account and QoS limits

Where Slurm accounting is available, check the default account and its association. If the user has selected an account, inspect that one instead. Set `qos` from the applicable job or partition QoS before querying its policy.

```bash
sacctmgr -P show user where name="$USER" format=User,DefaultAccount
sacctmgr -P show assoc where user="$USER" format=Cluster,Account,Partition,DefaultQOS,QOS,MaxJobs,MaxSubmitJobs,MaxWall,MaxTRES,MaxTRESPerNode
sacctmgr -P show qos where name="$qos" format=Name,Flags,MaxWall,MaxTRESPerJob,MaxTRESPerNode,MaxJobsPU,MaxJobsPA,MaxSubmitJobsPU,MaxSubmitJobsPA
```

Check per-job or per-node CPU and memory in the tracked resource (TRES) fields, wall time in `MaxWall`, and running and submitted job counts for arrays. Account for inherited limits, both job and partition QoS, and any site submission rules. Missing or blank values can reflect inheritance or restricted visibility. If a necessary limit remains unclear, consult the site's documentation or use `sbatch --test-only` where supported for the proposed submission.

[SchedMD sacctmgr](https://slurm.schedmd.com/sacctmgr.html) · [Resource limits](https://slurm.schedmd.com/resource_limits.html) · [Quality of service](https://slurm.schedmd.com/qos.html)

## Use previous runs to size the job

For a comparable job, set `job_id` to its Slurm ID and inspect the job and step records when accounting data is available.

```bash
sacct -j "$job_id" -o JobID,State,ExitCode,Elapsed,Timelimit,AllocCPUS,TotalCPU,ReqMem,MaxRSS
```

Check the `.batch` row for direct commands or the relevant job step for an `srun` command. Use elapsed time and reported peak RSS to size the next request with headroom. Compare `TotalCPU` with elapsed time and allocated CPUs when deciding whether fewer CPUs are worth testing on a comparable run. Peak RSS is a task-level accounting statistic whose availability and coverage depend on the cluster configuration. For arrays, use representative inputs and allow for variation in their resource needs.

[SchedMD sacct](https://slurm.schedmd.com/sacct.html)
