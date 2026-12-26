# Chapter 6. Simulating the Print Shop

*Simula 67 Programming Guide* · [Contents](README.md) · [Index](index.md)

## Prepare a hand calculation

The printer is free at time zero. For each job, take the later of its arrival and the previous finish as the time service starts. Add the page count to obtain the finish. Subtract the arrival from the start to obtain the wait.

| Job | Arrival | Pages | Start | Finish | Wait |
| --- | ---: | ---: | ---: | ---: | ---: |
| 1 | 0 | 4 | 0 | 4 | 0 |
| 2 | 1 | 2 | 4 | 6 | 3 |
| 3 | 2 | 1 | 6 | 7 | 4 |

The last job leaves at minute 7. Total waiting is also 7 minutes. These figures happen to be equal for this input. They measure different things.

**Listing 6.1 — `printer.sim`**

```simula
simulation begin
    ref(head) line;
    boolean busy;
    integer completed;
    real waiting;

    process class Job(id,pages); integer id,pages;
    begin
        real arrived;
        ref(Job) nextJob;
        arrived := time;
        if busy then wait(line);
        busy := true;
        waiting := waiting + (time-arrived);
        outint(id,2); outfix(time,0,4);
        hold(pages);
        outfix(time,0,4); outimage;
        completed := completed+1;
        if line.empty then busy := false
        else begin
            nextJob :- line.first qua Job;
            nextJob.out;
            activate nextJob after current
        end
    end;

    line :- new head;
    activate new Job(1,4);
    hold(1);
    activate new Job(2,2);
    hold(1);
    activate new Job(3,1);
    hold(6);
    outtext("completed"); outint(completed,2);
    outtext("  waiting"); outfix(waiting,1,5); outimage
end
```

**Output**

```text
 1   0   4
 2   4   6
 3   6   7
completed 3  waiting  7.0
```

## Trace the second job

1. At time 1, the main program activates Job 2. Its local `arrived` receives 1.
2. The printer is busy. WAIT places the job in `line` and passivates it. The job has no scheduled completion at this point.
3. At time 4, Job 1 completes its HOLD. It takes the first waiting job out of the line and schedules it after the current process. The printer remains reserved.
4. Job 2 continues just after WAIT. Its local `arrived` still holds 1. The clock now reads 4. The difference contributes 3 minutes to `waiting`.
5. The second HOLD finishes at time 6. Job 2 hands the printer to Job 3.

The main program's last HOLD starts at time 2 and runs for six minutes. The report therefore occurs at time 8. This fixed stopping time is justified by the hand calculation. For unknown workloads arrange an explicit completion signal or report unfinished jobs at the stopping time.

## Check the model before adding variation

The program prints the job number and start before HOLD and the finish afterwards. This works because only one printer can be serving a job. With two printers another process could start a line before the first finished it. Save the start time and write the entire record at completion in such a model.

To investigate random service times, first preserve this deterministic version. Then introduce a seed variable, set it once, and use a positive service duration such as `randint(1,4,seed)`. Record the seed, mode and stopping criterion. A single random run does not estimate long-run waiting reliably.

**Exercise 5.** Let Job 1 take two minutes. Determine the waiting time for each job and check whether changing the order of the two events at minute 2 could let Job 3 pass Job 2. [Answer](answers.md#exercise-5).

---

[Previous](queues.md) · [Contents](README.md) · [Next — Chapter 7. Combining Separately Compiled Programs](libraries.md)
