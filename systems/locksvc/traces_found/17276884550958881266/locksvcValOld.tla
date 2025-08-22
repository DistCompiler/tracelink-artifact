---- MODULE locksvcValidate ----
EXTENDS Sequences, Integers, TLC, FiniteSetsExt

CONSTANT defaultInitValue

BUFFER_SIZE == 99
NUM_CONSUMERS == 1
NUM_PRODUCERS == 1
PRODUCER == 0

VARIABLES __clock, hasLock, msg, network, pc, q, stream

vars == <<__clock, hasLock, msg, network, pc, q, stream>>

__clock_merge(__clk1, __clk2) ==
  LET wholeDomain == DOMAIN __clk1 \cup DOMAIN __clk2
      whole(__clk) ==
        [__idx \in wholeDomain |-> IF __idx \in DOMAIN __clk THEN __clk[__idx] ELSE 0]
  IN  [__idx \in wholeDomain |-> Max({whole(__clk1)[__idx], whole(__clk2)[__idx]})]

__clock_check(self, clock__) ==
  LET wholeDomain == DOMAIN __clock \cup DOMAIN clock__
      whole(__clk) ==
        [__idx \in wholeDomain |-> IF __idx \in DOMAIN __clk THEN __clk[__idx] ELSE 0]
  IN  /\ whole(__clock)[self] + 1 = whole(clock__)[self]
      /\ __clock' = __clock_merge(__clock, clock__)

__state_get == [
  hasLock |-> hasLock, 
  msg |-> msg, 
  network |-> network, 
  pc |-> pc, 
  q |-> q, 
  stream |-> stream]

__state_set(__state_prime) ==
  /\ hasLock' = __state_prime.hasLock
  /\ msg' = __state_prime.msg
  /\ network' = __state_prime.network
  /\ pc' = __state_prime.pc
  /\ q' = __state_prime.q
  /\ stream' = __state_prime.stream

__instance == INSTANCE locksvc

__defns == INSTANCE locksvcValidateDefns

Init ==
  /\ __instance!Init
  /\ __clock = <<>>

AServer_serverLoop_0 ==
  /\ IF 0 \in DOMAIN __clock THEN __clock[0] = 0 ELSE TRUE
  /\ pc[0] = "serverLoop"
  /\ LET __state0 == __state_get
     IN  /\ LET __state1 == [__state0 EXCEPT !.pc[0] = "serverReceive"]
            IN  /\ __clock_check(0, 0 :> 1)
                /\ __state_set(__state1)

AClient_acquireLock_0 ==
  /\ IF 1 \in DOMAIN __clock THEN __clock[1] = 0 ELSE TRUE
  /\ pc[1] = "acquireLock"
  /\ LET __state0 == __state_get
     IN  /\ __clock_check(1, 1 :> 1)
         /\ __state_set(__state0)

AClient_acquireLock_1 ==
  /\ 1 \in DOMAIN __clock /\ __clock[1] = 1
  /\ pc[1] = "acquireLock"
  /\ LET __state0 == __state_get
     IN  /\ __defns!network_write(__state0, 1, 0, (("from") :> (1) @@ ("type") :> (1)), LAMBDA __state1:
              /\ LET __state2 == [__state1 EXCEPT !.pc[1] = "criticalSection"]
                 IN  /\ __clock_check(1, 1 :> 2)
                     /\ __state_set(__state2))

AClient_acquireLock_2 ==
  /\ IF 2 \in DOMAIN __clock THEN __clock[2] = 0 ELSE TRUE
  /\ pc[2] = "acquireLock"
  /\ LET __state0 == __state_get
     IN  /\ __defns!network_write(__state0, 2, 0, (("from") :> (2) @@ ("type") :> (1)), LAMBDA __state1:
              /\ LET __state2 == [__state1 EXCEPT !.pc[2] = "criticalSection"]
                 IN  /\ __clock_check(2, 2 :> 1)
                     /\ __state_set(__state2))

AClient_acquireLock_3 ==
  /\ IF 3 \in DOMAIN __clock THEN __clock[3] = 0 ELSE TRUE
  /\ pc[3] = "acquireLock"
  /\ LET __state0 == __state_get
     IN  /\ __clock_check(3, 3 :> 1)
         /\ __state_set(__state0)

AClient_acquireLock_4 ==
  /\ 3 \in DOMAIN __clock /\ __clock[3] = 1
  /\ pc[3] = "acquireLock"
  /\ LET __state0 == __state_get
     IN  /\ __defns!network_write(__state0, 3, 0, (("from") :> (3) @@ ("type") :> (1)), LAMBDA __state1:
              /\ LET __state2 == [__state1 EXCEPT !.pc[3] = "criticalSection"]
                 IN  /\ __clock_check(3, 3 :> 2)
                     /\ __state_set(__state2))

AClient_acquireLock_5 ==
  /\ IF 4 \in DOMAIN __clock THEN __clock[4] = 0 ELSE TRUE
  /\ pc[4] = "acquireLock"
  /\ LET __state0 == __state_get
     IN  /\ __clock_check(4, 4 :> 1)
         /\ __state_set(__state0)

AClient_acquireLock_6 ==
  /\ 4 \in DOMAIN __clock /\ __clock[4] = 1
  /\ pc[4] = "acquireLock"
  /\ LET __state0 == __state_get
     IN  /\ __defns!network_write(__state0, 4, 0, (("from") :> (4) @@ ("type") :> (1)), LAMBDA __state1:
              /\ LET __state2 == [__state1 EXCEPT !.pc[4] = "criticalSection"]
                 IN  /\ __clock_check(4, 4 :> 2)
                     /\ __state_set(__state2))

AClient_acquireLock_7 ==
  /\ IF 5 \in DOMAIN __clock THEN __clock[5] = 0 ELSE TRUE
  /\ pc[5] = "acquireLock"
  /\ LET __state0 == __state_get
     IN  /\ __clock_check(5, 5 :> 1)
         /\ __state_set(__state0)

AClient_acquireLock_8 ==
  /\ 5 \in DOMAIN __clock /\ __clock[5] = 1
  /\ pc[5] = "acquireLock"
  /\ LET __state0 == __state_get
     IN  /\ __defns!network_write(__state0, 5, 0, (("from") :> (5) @@ ("type") :> (1)), LAMBDA __state1:
              /\ LET __state2 == [__state1 EXCEPT !.pc[5] = "criticalSection"]
                 IN  /\ __clock_check(5, 5 :> 2)
                     /\ __state_set(__state2))
Next ==
  \/ AClient_acquireLock_0
  \/ AClient_acquireLock_1
  \/ AClient_acquireLock_2
  \/ AClient_acquireLock_3
  \/ AClient_acquireLock_4
  \/ AClient_acquireLock_5
  \/ AClient_acquireLock_6
  \/ AClient_acquireLock_7
  \/ AClient_acquireLock_8
  \/ AServer_serverLoop_0

RECURSIVE ClockSum(_)

ClockSum(clock__) ==
  IF   clock__ = <<>>
  THEN 0
  ELSE LET __idx == CHOOSE i \in DOMAIN clock__ : TRUE
       IN  clock__[__idx] + ClockSum([__i \in DOMAIN clock__ \ {__idx} |-> clock__[__i]])

LoopAtEnd ==
  /\ ClockSum(__clock) = 10
  /\ UNCHANGED vars

Spec ==
  /\ Init
  /\ [][Next \/ LoopAtEnd]_vars

IsRefinement == [][__instance!Next]_vars

====
