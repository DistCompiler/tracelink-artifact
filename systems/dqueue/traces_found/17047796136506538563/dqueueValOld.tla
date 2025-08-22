---- MODULE dqueueValidate ----
EXTENDS Sequences, Integers, TLC, FiniteSetsExt

CONSTANT defaultInitValue

BUFFER_SIZE == 99
NUM_CONSUMERS == 1
NUM_PRODUCERS == 1
PRODUCER == 0

VARIABLES __clock, network, pc, processor, requester, stream

vars == <<__clock, network, pc, processor, requester, stream>>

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
  network |-> network, 
  pc |-> pc, 
  processor |-> processor, 
  requester |-> requester, 
  stream |-> stream]

__state_set(__state_prime) ==
  /\ network' = __state_prime.network
  /\ pc' = __state_prime.pc
  /\ processor' = __state_prime.processor
  /\ requester' = __state_prime.requester
  /\ stream' = __state_prime.stream

__instance == INSTANCE dqueue

__defns == INSTANCE dqueueValidateDefns

Init ==
  /\ __instance!Init
  /\ __clock = <<>>

AProducer_p_0 ==
  /\ IF 0 \in DOMAIN __clock THEN __clock[0] = 0 ELSE TRUE
  /\ pc[0] = "p"
  /\ LET __state0 == __state_get
     IN  /\ LET __state1 == [__state0 EXCEPT !.pc[0] = "p1"]
            IN  /\ __clock_check(0, 0 :> 1)
                /\ __state_set(__state1)

AProducer_p1_0 ==
  /\ 0 \in DOMAIN __clock /\ __clock[0] = 1
  /\ pc[0] = "p1"
  /\ LET __state0 == __state_get
     IN  /\ __defns!network_read(__state0, 0, 0, 1, LAMBDA __state1:
              /\ LET __state2 == [__state1 EXCEPT !.requester[0] = 1]
                 IN  /\ LET __state3 == [__state2 EXCEPT !.pc[0] = "p2"]
                        IN  /\ __clock_check(0, 0 :> 2 @@ 1 :> 2)
                            /\ __state_set(__state3))

AConsumer_c_0 ==
  /\ IF 1 \in DOMAIN __clock THEN __clock[1] = 0 ELSE TRUE
  /\ pc[1] = "c"
  /\ LET __state0 == __state_get
     IN  /\ LET __state1 == [__state0 EXCEPT !.pc[1] = "c1"]
            IN  /\ __clock_check(1, 1 :> 1)
                /\ __state_set(__state1)

AConsumer_c1_0 ==
  /\ 1 \in DOMAIN __clock /\ __clock[1] = 1
  /\ pc[1] = "c1"
  /\ LET __state0 == __state_get
     IN  /\ __defns!network_write(__state0, 1, 0, 1, LAMBDA __state1:
              /\ LET __state2 == [__state1 EXCEPT !.pc[1] = "c2"]
                 IN  /\ __clock_check(1, 1 :> 2)
                     /\ __state_set(__state2))
Next ==
  \/ AConsumer_c_0
  \/ AConsumer_c1_0
  \/ AProducer_p_0
  \/ AProducer_p1_0

RECURSIVE ClockSum(_)

ClockSum(clock__) ==
  IF   clock__ = <<>>
  THEN 0
  ELSE LET __idx == CHOOSE i \in DOMAIN clock__ : TRUE
       IN  clock__[__idx] + ClockSum([__i \in DOMAIN clock__ \ {__idx} |-> clock__[__i]])

LoopAtEnd ==
  /\ ClockSum(__clock) = 4
  /\ UNCHANGED vars

Spec ==
  /\ Init
  /\ [][Next \/ LoopAtEnd]_vars

IsRefinement == [][__instance!Next]_vars

====
