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

AServer_serverReceive_0 ==
  /\ 0 \in DOMAIN __clock /\ __clock[0] = 1
  /\ pc[0] = "serverReceive"
  /\ LET __state0 == __state_get
     IN  /\ __defns!network_read(__state0, 0, 0, (("from") :> (4) @@ ("type") :> (1)), LAMBDA __state1:
              /\ LET __state2 == [__state1 EXCEPT !.msg[0] = (("from") :> (4) @@ ("type") :> (1))]
                 IN  /\ LET __state3 == [__state2 EXCEPT !.pc[0] = "serverRespond"]
                        IN  /\ __clock_check(0, 0 :> 2 @@ 4 :> 2)
                            /\ __state_set(__state3))

AServer_serverRespond_0 ==
  /\ 0 \in DOMAIN __clock /\ __clock[0] = 2
  /\ pc[0] = "serverRespond"
  /\ LET __state0 == __state_get
     IN  /\ __state0.msg[0] = (("from") :> (4) @@ ("type") :> (1))
         /\ __state0.q[0] = <<>>
         /\ __state0.msg[0] = (("from") :> (4) @@ ("type") :> (1))
         /\ __defns!network_write(__state0, 0, 4, 3, LAMBDA __state1:
              /\ __state1.q[0] = <<>>
              /\ __state1.msg[0] = (("from") :> (4) @@ ("type") :> (1))
              /\ LET __state2 == [__state1 EXCEPT !.q[0] = <<4>>]
                 IN  /\ LET __state3 == [__state2 EXCEPT !.pc[0] = "serverLoop"]
                        IN  /\ __clock_check(0, 0 :> 3 @@ 4 :> 2)
                            /\ __state_set(__state3))

AServer_serverLoop_1 ==
  /\ 0 \in DOMAIN __clock /\ __clock[0] = 3
  /\ pc[0] = "serverLoop"
  /\ LET __state0 == __state_get
     IN  /\ LET __state1 == [__state0 EXCEPT !.pc[0] = "serverReceive"]
            IN  /\ __clock_check(0, 0 :> 4 @@ 4 :> 2)
                /\ __state_set(__state1)

AServer_serverReceive_1 ==
  /\ 0 \in DOMAIN __clock /\ __clock[0] = 4
  /\ pc[0] = "serverReceive"
  /\ LET __state0 == __state_get
     IN  /\ __defns!network_read(__state0, 0, 0, (("from") :> (5) @@ ("type") :> (1)), LAMBDA __state1:
              /\ LET __state2 == [__state1 EXCEPT !.msg[0] = (("from") :> (5) @@ ("type") :> (1))]
                 IN  /\ LET __state3 == [__state2 EXCEPT !.pc[0] = "serverRespond"]
                        IN  /\ __clock_check(0, 0 :> 5 @@ 4 :> 2 @@ 5 :> 2)
                            /\ __state_set(__state3))

AServer_serverRespond_1 ==
  /\ 0 \in DOMAIN __clock /\ __clock[0] = 5
  /\ pc[0] = "serverRespond"
  /\ LET __state0 == __state_get
     IN  /\ __state0.msg[0] = (("from") :> (5) @@ ("type") :> (1))
         /\ __state0.q[0] = <<4>>
         /\ __state0.q[0] = <<4>>
         /\ __state0.msg[0] = (("from") :> (5) @@ ("type") :> (1))
         /\ LET __state1 == [__state0 EXCEPT !.q[0] = <<4, 5>>]
            IN  /\ LET __state2 == [__state1 EXCEPT !.pc[0] = "serverLoop"]
                   IN  /\ __clock_check(0, 0 :> 6 @@ 4 :> 2 @@ 5 :> 2)
                       /\ __state_set(__state2)

AServer_serverLoop_2 ==
  /\ 0 \in DOMAIN __clock /\ __clock[0] = 6
  /\ pc[0] = "serverLoop"
  /\ LET __state0 == __state_get
     IN  /\ LET __state1 == [__state0 EXCEPT !.pc[0] = "serverReceive"]
            IN  /\ __clock_check(0, 0 :> 7 @@ 4 :> 2 @@ 5 :> 2)
                /\ __state_set(__state1)

AServer_serverReceive_2 ==
  /\ 0 \in DOMAIN __clock /\ __clock[0] = 7
  /\ pc[0] = "serverReceive"
  /\ LET __state0 == __state_get
     IN  /\ __defns!network_read(__state0, 0, 0, (("from") :> (3) @@ ("type") :> (1)), LAMBDA __state1:
              /\ LET __state2 == [__state1 EXCEPT !.msg[0] = (("from") :> (3) @@ ("type") :> (1))]
                 IN  /\ LET __state3 == [__state2 EXCEPT !.pc[0] = "serverRespond"]
                        IN  /\ __clock_check(0, 0 :> 8 @@ 4 :> 2 @@ 5 :> 2 @@ 3 :> 3)
                            /\ __state_set(__state3))

AServer_serverRespond_2 ==
  /\ 0 \in DOMAIN __clock /\ __clock[0] = 8
  /\ pc[0] = "serverRespond"
  /\ LET __state0 == __state_get
     IN  /\ __state0.msg[0] = (("from") :> (3) @@ ("type") :> (1))
         /\ __state0.q[0] = <<4, 5>>
         /\ __state0.q[0] = <<4, 5>>
         /\ __state0.msg[0] = (("from") :> (3) @@ ("type") :> (1))
         /\ LET __state1 == [__state0 EXCEPT !.q[0] = <<4, 5, 3>>]
            IN  /\ LET __state2 == [__state1 EXCEPT !.pc[0] = "serverLoop"]
                   IN  /\ __clock_check(0, 0 :> 9 @@ 4 :> 2 @@ 5 :> 2 @@ 3 :> 3)
                       /\ __state_set(__state2)

AServer_serverLoop_3 ==
  /\ 0 \in DOMAIN __clock /\ __clock[0] = 9
  /\ pc[0] = "serverLoop"
  /\ LET __state0 == __state_get
     IN  /\ LET __state1 == [__state0 EXCEPT !.pc[0] = "serverReceive"]
            IN  /\ __clock_check(0, 0 :> 10 @@ 4 :> 2 @@ 5 :> 2 @@ 3 :> 3)
                /\ __state_set(__state1)

AServer_serverReceive_3 ==
  /\ 0 \in DOMAIN __clock /\ __clock[0] = 10
  /\ pc[0] = "serverReceive"
  /\ LET __state0 == __state_get
     IN  /\ __defns!network_read(__state0, 0, 0, (("from") :> (1) @@ ("type") :> (1)), LAMBDA __state1:
              /\ LET __state2 == [__state1 EXCEPT !.msg[0] = (("from") :> (1) @@ ("type") :> (1))]
                 IN  /\ LET __state3 == [__state2 EXCEPT !.pc[0] = "serverRespond"]
                        IN  /\ __clock_check(0, 0 :> 11 @@ 4 :> 2 @@ 5 :> 2 @@ 3 :> 3 @@ 1 :> 3)
                            /\ __state_set(__state3))

AServer_serverRespond_3 ==
  /\ 0 \in DOMAIN __clock /\ __clock[0] = 11
  /\ pc[0] = "serverRespond"
  /\ LET __state0 == __state_get
     IN  /\ __state0.msg[0] = (("from") :> (1) @@ ("type") :> (1))
         /\ __state0.q[0] = <<4, 5, 3>>
         /\ __state0.q[0] = <<4, 5, 3>>
         /\ __state0.msg[0] = (("from") :> (1) @@ ("type") :> (1))
         /\ LET __state1 == [__state0 EXCEPT !.q[0] = <<4, 5, 3, 1>>]
            IN  /\ LET __state2 == [__state1 EXCEPT !.pc[0] = "serverLoop"]
                   IN  /\ __clock_check(0, 0 :> 12 @@ 4 :> 2 @@ 5 :> 2 @@ 3 :> 3 @@ 1 :> 3)
                       /\ __state_set(__state2)

AServer_serverLoop_4 ==
  /\ 0 \in DOMAIN __clock /\ __clock[0] = 12
  /\ pc[0] = "serverLoop"
  /\ LET __state0 == __state_get
     IN  /\ LET __state1 == [__state0 EXCEPT !.pc[0] = "serverReceive"]
            IN  /\ __clock_check(0, 0 :> 13 @@ 4 :> 2 @@ 5 :> 2 @@ 3 :> 3 @@ 1 :> 3)
                /\ __state_set(__state1)

AServer_serverReceive_4 ==
  /\ 0 \in DOMAIN __clock /\ __clock[0] = 13
  /\ pc[0] = "serverReceive"
  /\ LET __state0 == __state_get
     IN  /\ __defns!network_read(__state0, 0, 0, (("from") :> (2) @@ ("type") :> (1)), LAMBDA __state1:
              /\ LET __state2 == [__state1 EXCEPT !.msg[0] = (("from") :> (2) @@ ("type") :> (1))]
                 IN  /\ LET __state3 == [__state2 EXCEPT !.pc[0] = "serverRespond"]
                        IN  /\ __clock_check(0, 0 :> 14 @@ 4 :> 2 @@ 5 :> 2 @@ 3 :> 3 @@ 1 :> 3 @@ 2 :> 3)
                            /\ __state_set(__state3))

AServer_serverRespond_4 ==
  /\ 0 \in DOMAIN __clock /\ __clock[0] = 14
  /\ pc[0] = "serverRespond"
  /\ LET __state0 == __state_get
     IN  /\ __state0.msg[0] = (("from") :> (2) @@ ("type") :> (1))
         /\ __state0.q[0] = <<4, 5, 3, 1>>
         /\ __state0.q[0] = <<4, 5, 3, 1>>
         /\ __state0.msg[0] = (("from") :> (2) @@ ("type") :> (1))
         /\ LET __state1 == [__state0 EXCEPT !.q[0] = <<4, 5, 3, 1, 2>>]
            IN  /\ LET __state2 == [__state1 EXCEPT !.pc[0] = "serverLoop"]
                   IN  /\ __clock_check(0, 0 :> 15 @@ 4 :> 2 @@ 5 :> 2 @@ 3 :> 3 @@ 1 :> 3 @@ 2 :> 3)
                       /\ __state_set(__state2)

AServer_serverLoop_5 ==
  /\ 0 \in DOMAIN __clock /\ __clock[0] = 15
  /\ pc[0] = "serverLoop"
  /\ LET __state0 == __state_get
     IN  /\ LET __state1 == [__state0 EXCEPT !.pc[0] = "serverReceive"]
            IN  /\ __clock_check(0, 0 :> 16 @@ 4 :> 2 @@ 5 :> 2 @@ 3 :> 3 @@ 1 :> 3 @@ 2 :> 3)
                /\ __state_set(__state1)

AServer_serverReceive_5 ==
  /\ 0 \in DOMAIN __clock /\ __clock[0] = 16
  /\ pc[0] = "serverReceive"
  /\ LET __state0 == __state_get
     IN  /\ __defns!network_read(__state0, 0, 0, (("from") :> (4) @@ ("type") :> (2)), LAMBDA __state1:
              /\ LET __state2 == [__state1 EXCEPT !.msg[0] = (("from") :> (4) @@ ("type") :> (2))]
                 IN  /\ LET __state3 == [__state2 EXCEPT !.pc[0] = "serverRespond"]
                        IN  /\ __clock_check(0, 0 :> 17 @@ 4 :> 4 @@ 5 :> 2 @@ 3 :> 3 @@ 1 :> 3 @@ 2 :> 3)
                            /\ __state_set(__state3))

AServer_serverRespond_5 ==
  /\ 0 \in DOMAIN __clock /\ __clock[0] = 17
  /\ pc[0] = "serverRespond"
  /\ LET __state0 == __state_get
     IN  /\ __state0.msg[0] = (("from") :> (4) @@ ("type") :> (2))
         /\ __state0.msg[0] = (("from") :> (4) @@ ("type") :> (2))
         /\ __state0.q[0] = <<4, 5, 3, 1, 2>>
         /\ LET __state1 == [__state0 EXCEPT !.q[0] = <<5, 3, 1, 2>>]
            IN  /\ __state1.q[0] = <<5, 3, 1, 2>>
                /\ __state1.q[0] = <<5, 3, 1, 2>>
                /\ __defns!network_write(__state1, 0, 5, 3, LAMBDA __state2:
                     /\ LET __state3 == [__state2 EXCEPT !.pc[0] = "serverLoop"]
                        IN  /\ __clock_check(0, 0 :> 18 @@ 4 :> 4 @@ 5 :> 2 @@ 3 :> 3 @@ 1 :> 3 @@ 2 :> 3)
                            /\ __state_set(__state3))

AServer_serverLoop_6 ==
  /\ 0 \in DOMAIN __clock /\ __clock[0] = 18
  /\ pc[0] = "serverLoop"
  /\ LET __state0 == __state_get
     IN  /\ LET __state1 == [__state0 EXCEPT !.pc[0] = "serverReceive"]
            IN  /\ __clock_check(0, 0 :> 19 @@ 4 :> 4 @@ 5 :> 2 @@ 3 :> 3 @@ 1 :> 3 @@ 2 :> 3)
                /\ __state_set(__state1)

AServer_serverReceive_6 ==
  /\ 0 \in DOMAIN __clock /\ __clock[0] = 19
  /\ pc[0] = "serverReceive"
  /\ LET __state0 == __state_get
     IN  /\ __defns!network_read(__state0, 0, 0, (("from") :> (5) @@ ("type") :> (2)), LAMBDA __state1:
              /\ LET __state2 == [__state1 EXCEPT !.msg[0] = (("from") :> (5) @@ ("type") :> (2))]
                 IN  /\ LET __state3 == [__state2 EXCEPT !.pc[0] = "serverRespond"]
                        IN  /\ __clock_check(0, 0 :> 20 @@ 4 :> 4 @@ 5 :> 4 @@ 3 :> 3 @@ 1 :> 3 @@ 2 :> 3)
                            /\ __state_set(__state3))

AServer_serverRespond_6 ==
  /\ 0 \in DOMAIN __clock /\ __clock[0] = 20
  /\ pc[0] = "serverRespond"
  /\ LET __state0 == __state_get
     IN  /\ __state0.msg[0] = (("from") :> (5) @@ ("type") :> (2))
         /\ __state0.msg[0] = (("from") :> (5) @@ ("type") :> (2))
         /\ __state0.q[0] = <<5, 3, 1, 2>>
         /\ LET __state1 == [__state0 EXCEPT !.q[0] = <<3, 1, 2>>]
            IN  /\ __state1.q[0] = <<3, 1, 2>>
                /\ __state1.q[0] = <<3, 1, 2>>
                /\ __defns!network_write(__state1, 0, 3, 3, LAMBDA __state2:
                     /\ LET __state3 == [__state2 EXCEPT !.pc[0] = "serverLoop"]
                        IN  /\ __clock_check(0, 0 :> 21 @@ 4 :> 4 @@ 5 :> 4 @@ 3 :> 3 @@ 1 :> 3 @@ 2 :> 3)
                            /\ __state_set(__state3))

AServer_serverLoop_7 ==
  /\ 0 \in DOMAIN __clock /\ __clock[0] = 21
  /\ pc[0] = "serverLoop"
  /\ LET __state0 == __state_get
     IN  /\ LET __state1 == [__state0 EXCEPT !.pc[0] = "serverReceive"]
            IN  /\ __clock_check(0, 0 :> 22 @@ 4 :> 4 @@ 5 :> 4 @@ 3 :> 3 @@ 1 :> 3 @@ 2 :> 3)
                /\ __state_set(__state1)

AServer_serverReceive_7 ==
  /\ 0 \in DOMAIN __clock /\ __clock[0] = 22
  /\ pc[0] = "serverReceive"
  /\ LET __state0 == __state_get
     IN  /\ __defns!network_read(__state0, 0, 0, (("from") :> (3) @@ ("type") :> (2)), LAMBDA __state1:
              /\ LET __state2 == [__state1 EXCEPT !.msg[0] = (("from") :> (3) @@ ("type") :> (2))]
                 IN  /\ LET __state3 == [__state2 EXCEPT !.pc[0] = "serverRespond"]
                        IN  /\ __clock_check(0, 0 :> 23 @@ 4 :> 4 @@ 5 :> 4 @@ 3 :> 5 @@ 1 :> 3 @@ 2 :> 3)
                            /\ __state_set(__state3))

AServer_serverRespond_7 ==
  /\ 0 \in DOMAIN __clock /\ __clock[0] = 23
  /\ pc[0] = "serverRespond"
  /\ LET __state0 == __state_get
     IN  /\ __state0.msg[0] = (("from") :> (3) @@ ("type") :> (2))
         /\ __state0.msg[0] = (("from") :> (3) @@ ("type") :> (2))
         /\ __state0.q[0] = <<3, 1, 2>>
         /\ LET __state1 == [__state0 EXCEPT !.q[0] = <<1, 2>>]
            IN  /\ __state1.q[0] = <<1, 2>>
                /\ __state1.q[0] = <<1, 2>>
                /\ __defns!network_write(__state1, 0, 1, 3, LAMBDA __state2:
                     /\ LET __state3 == [__state2 EXCEPT !.pc[0] = "serverLoop"]
                        IN  /\ __clock_check(0, 0 :> 24 @@ 4 :> 4 @@ 5 :> 4 @@ 3 :> 5 @@ 1 :> 3 @@ 2 :> 3)
                            /\ __state_set(__state3))

AServer_serverLoop_8 ==
  /\ 0 \in DOMAIN __clock /\ __clock[0] = 24
  /\ pc[0] = "serverLoop"
  /\ LET __state0 == __state_get
     IN  /\ LET __state1 == [__state0 EXCEPT !.pc[0] = "serverReceive"]
            IN  /\ __clock_check(0, 0 :> 25 @@ 4 :> 4 @@ 5 :> 4 @@ 3 :> 5 @@ 1 :> 3 @@ 2 :> 3)
                /\ __state_set(__state1)

AServer_serverReceive_8 ==
  /\ 0 \in DOMAIN __clock /\ __clock[0] = 25
  /\ pc[0] = "serverReceive"
  /\ LET __state0 == __state_get
     IN  /\ __defns!network_read(__state0, 0, 0, (("from") :> (1) @@ ("type") :> (2)), LAMBDA __state1:
              /\ LET __state2 == [__state1 EXCEPT !.msg[0] = (("from") :> (1) @@ ("type") :> (2))]
                 IN  /\ LET __state3 == [__state2 EXCEPT !.pc[0] = "serverRespond"]
                        IN  /\ __clock_check(0, 0 :> 26 @@ 4 :> 4 @@ 5 :> 4 @@ 3 :> 5 @@ 1 :> 5 @@ 2 :> 3)
                            /\ __state_set(__state3))

AServer_serverRespond_8 ==
  /\ 0 \in DOMAIN __clock /\ __clock[0] = 26
  /\ pc[0] = "serverRespond"
  /\ LET __state0 == __state_get
     IN  /\ __state0.msg[0] = (("from") :> (1) @@ ("type") :> (2))
         /\ __state0.msg[0] = (("from") :> (1) @@ ("type") :> (2))
         /\ __state0.q[0] = <<1, 2>>
         /\ LET __state1 == [__state0 EXCEPT !.q[0] = <<2>>]
            IN  /\ __state1.q[0] = <<2>>
                /\ __state1.q[0] = <<2>>
                /\ __defns!network_write(__state1, 0, 2, 3, LAMBDA __state2:
                     /\ LET __state3 == [__state2 EXCEPT !.pc[0] = "serverLoop"]
                        IN  /\ __clock_check(0, 0 :> 27 @@ 4 :> 4 @@ 5 :> 4 @@ 3 :> 5 @@ 1 :> 5 @@ 2 :> 3)
                            /\ __state_set(__state3))

AServer_serverLoop_9 ==
  /\ 0 \in DOMAIN __clock /\ __clock[0] = 27
  /\ pc[0] = "serverLoop"
  /\ LET __state0 == __state_get
     IN  /\ LET __state1 == [__state0 EXCEPT !.pc[0] = "serverReceive"]
            IN  /\ __clock_check(0, 0 :> 28 @@ 4 :> 4 @@ 5 :> 4 @@ 3 :> 5 @@ 1 :> 5 @@ 2 :> 3)
                /\ __state_set(__state1)

AServer_serverReceive_9 ==
  /\ 0 \in DOMAIN __clock /\ __clock[0] = 28
  /\ pc[0] = "serverReceive"
  /\ LET __state0 == __state_get
     IN  /\ __defns!network_read(__state0, 0, 0, (("from") :> (2) @@ ("type") :> (2)), LAMBDA __state1:
              /\ LET __state2 == [__state1 EXCEPT !.msg[0] = (("from") :> (2) @@ ("type") :> (2))]
                 IN  /\ LET __state3 == [__state2 EXCEPT !.pc[0] = "serverRespond"]
                        IN  /\ __clock_check(0, 0 :> 29 @@ 4 :> 4 @@ 5 :> 4 @@ 3 :> 5 @@ 1 :> 5 @@ 2 :> 5)
                            /\ __state_set(__state3))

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
     IN  /\ __clock_check(1, 1 :> 2)
         /\ __state_set(__state0)

AClient_acquireLock_2 ==
  /\ 1 \in DOMAIN __clock /\ __clock[1] = 2
  /\ pc[1] = "acquireLock"
  /\ LET __state0 == __state_get
     IN  /\ __defns!network_write(__state0, 1, 0, (("from") :> (1) @@ ("type") :> (1)), LAMBDA __state1:
              /\ LET __state2 == [__state1 EXCEPT !.pc[1] = "criticalSection"]
                 IN  /\ __clock_check(1, 1 :> 3)
                     /\ __state_set(__state2))

AClient_criticalSection_0 ==
  /\ 1 \in DOMAIN __clock /\ __clock[1] = 3
  /\ pc[1] = "criticalSection"
  /\ LET __state0 == __state_get
     IN  /\ __defns!network_read(__state0, 1, 1, 3, LAMBDA __state1:
              /\ LET __state2 == [__state1 EXCEPT !.hasLock[1][1] = TRUE]
                 IN  /\ LET __state3 == [__state2 EXCEPT !.pc[1] = "unlock"]
                        IN  /\ __clock_check(1, 0 :> 24 @@ 4 :> 4 @@ 5 :> 4 @@ 3 :> 5 @@ 1 :> 4 @@ 2 :> 3)
                            /\ __state_set(__state3))

AClient_unlock_0 ==
  /\ 1 \in DOMAIN __clock /\ __clock[1] = 4
  /\ pc[1] = "unlock"
  /\ LET __state0 == __state_get
     IN  /\ LET __state1 == [__state0 EXCEPT !.hasLock[1][1] = FALSE]
            IN  /\ __defns!network_write(__state1, 1, 0, (("from") :> (1) @@ ("type") :> (2)), LAMBDA __state2:
                     /\ LET __state3 == [__state2 EXCEPT !.pc[1] = "Done"]
                        IN  /\ __clock_check(1, 0 :> 24 @@ 4 :> 4 @@ 5 :> 4 @@ 3 :> 5 @@ 1 :> 5 @@ 2 :> 3)
                            /\ __state_set(__state3))

AClient_acquireLock_3 ==
  /\ IF 2 \in DOMAIN __clock THEN __clock[2] = 0 ELSE TRUE
  /\ pc[2] = "acquireLock"
  /\ LET __state0 == __state_get
     IN  /\ __clock_check(2, 2 :> 1)
         /\ __state_set(__state0)

AClient_acquireLock_4 ==
  /\ 2 \in DOMAIN __clock /\ __clock[2] = 1
  /\ pc[2] = "acquireLock"
  /\ LET __state0 == __state_get
     IN  /\ __clock_check(2, 2 :> 2)
         /\ __state_set(__state0)

AClient_acquireLock_5 ==
  /\ 2 \in DOMAIN __clock /\ __clock[2] = 2
  /\ pc[2] = "acquireLock"
  /\ LET __state0 == __state_get
     IN  /\ __defns!network_write(__state0, 2, 0, (("from") :> (2) @@ ("type") :> (1)), LAMBDA __state1:
              /\ LET __state2 == [__state1 EXCEPT !.pc[2] = "criticalSection"]
                 IN  /\ __clock_check(2, 2 :> 3)
                     /\ __state_set(__state2))

AClient_criticalSection_1 ==
  /\ 2 \in DOMAIN __clock /\ __clock[2] = 3
  /\ pc[2] = "criticalSection"
  /\ LET __state0 == __state_get
     IN  /\ __defns!network_read(__state0, 2, 2, 3, LAMBDA __state1:
              /\ LET __state2 == [__state1 EXCEPT !.hasLock[2][2] = TRUE]
                 IN  /\ LET __state3 == [__state2 EXCEPT !.pc[2] = "unlock"]
                        IN  /\ __clock_check(2, 0 :> 27 @@ 4 :> 4 @@ 5 :> 4 @@ 3 :> 5 @@ 1 :> 5 @@ 2 :> 4)
                            /\ __state_set(__state3))

AClient_unlock_1 ==
  /\ 2 \in DOMAIN __clock /\ __clock[2] = 4
  /\ pc[2] = "unlock"
  /\ LET __state0 == __state_get
     IN  /\ LET __state1 == [__state0 EXCEPT !.hasLock[2][2] = FALSE]
            IN  /\ __defns!network_write(__state1, 2, 0, (("from") :> (2) @@ ("type") :> (2)), LAMBDA __state2:
                     /\ LET __state3 == [__state2 EXCEPT !.pc[2] = "Done"]
                        IN  /\ __clock_check(2, 0 :> 27 @@ 4 :> 4 @@ 5 :> 4 @@ 3 :> 5 @@ 1 :> 5 @@ 2 :> 5)
                            /\ __state_set(__state3))

AClient_acquireLock_6 ==
  /\ IF 3 \in DOMAIN __clock THEN __clock[3] = 0 ELSE TRUE
  /\ pc[3] = "acquireLock"
  /\ LET __state0 == __state_get
     IN  /\ __clock_check(3, 3 :> 1)
         /\ __state_set(__state0)

AClient_acquireLock_7 ==
  /\ 3 \in DOMAIN __clock /\ __clock[3] = 1
  /\ pc[3] = "acquireLock"
  /\ LET __state0 == __state_get
     IN  /\ __clock_check(3, 3 :> 2)
         /\ __state_set(__state0)

AClient_acquireLock_8 ==
  /\ 3 \in DOMAIN __clock /\ __clock[3] = 2
  /\ pc[3] = "acquireLock"
  /\ LET __state0 == __state_get
     IN  /\ __defns!network_write(__state0, 3, 0, (("from") :> (3) @@ ("type") :> (1)), LAMBDA __state1:
              /\ LET __state2 == [__state1 EXCEPT !.pc[3] = "criticalSection"]
                 IN  /\ __clock_check(3, 3 :> 3)
                     /\ __state_set(__state2))

AClient_criticalSection_2 ==
  /\ 3 \in DOMAIN __clock /\ __clock[3] = 3
  /\ pc[3] = "criticalSection"
  /\ LET __state0 == __state_get
     IN  /\ __defns!network_read(__state0, 3, 3, 3, LAMBDA __state1:
              /\ LET __state2 == [__state1 EXCEPT !.hasLock[3][3] = TRUE]
                 IN  /\ LET __state3 == [__state2 EXCEPT !.pc[3] = "unlock"]
                        IN  /\ __clock_check(3, 0 :> 21 @@ 4 :> 4 @@ 5 :> 4 @@ 3 :> 4 @@ 1 :> 3 @@ 2 :> 3)
                            /\ __state_set(__state3))

AClient_unlock_2 ==
  /\ 3 \in DOMAIN __clock /\ __clock[3] = 4
  /\ pc[3] = "unlock"
  /\ LET __state0 == __state_get
     IN  /\ LET __state1 == [__state0 EXCEPT !.hasLock[3][3] = FALSE]
            IN  /\ __defns!network_write(__state1, 3, 0, (("from") :> (3) @@ ("type") :> (2)), LAMBDA __state2:
                     /\ LET __state3 == [__state2 EXCEPT !.pc[3] = "Done"]
                        IN  /\ __clock_check(3, 0 :> 21 @@ 4 :> 4 @@ 5 :> 4 @@ 3 :> 5 @@ 1 :> 3 @@ 2 :> 3)
                            /\ __state_set(__state3))

AClient_acquireLock_9 ==
  /\ IF 4 \in DOMAIN __clock THEN __clock[4] = 0 ELSE TRUE
  /\ pc[4] = "acquireLock"
  /\ LET __state0 == __state_get
     IN  /\ __clock_check(4, 4 :> 1)
         /\ __state_set(__state0)

AClient_acquireLock_10 ==
  /\ 4 \in DOMAIN __clock /\ __clock[4] = 1
  /\ pc[4] = "acquireLock"
  /\ LET __state0 == __state_get
     IN  /\ __defns!network_write(__state0, 4, 0, (("from") :> (4) @@ ("type") :> (1)), LAMBDA __state1:
              /\ LET __state2 == [__state1 EXCEPT !.pc[4] = "criticalSection"]
                 IN  /\ __clock_check(4, 4 :> 2)
                     /\ __state_set(__state2))

AClient_criticalSection_3 ==
  /\ 4 \in DOMAIN __clock /\ __clock[4] = 2
  /\ pc[4] = "criticalSection"
  /\ LET __state0 == __state_get
     IN  /\ __defns!network_read(__state0, 4, 4, 3, LAMBDA __state1:
              /\ LET __state2 == [__state1 EXCEPT !.hasLock[4][4] = TRUE]
                 IN  /\ LET __state3 == [__state2 EXCEPT !.pc[4] = "unlock"]
                        IN  /\ __clock_check(4, 0 :> 3 @@ 4 :> 3)
                            /\ __state_set(__state3))

AClient_unlock_3 ==
  /\ 4 \in DOMAIN __clock /\ __clock[4] = 3
  /\ pc[4] = "unlock"
  /\ LET __state0 == __state_get
     IN  /\ LET __state1 == [__state0 EXCEPT !.hasLock[4][4] = FALSE]
            IN  /\ __defns!network_write(__state1, 4, 0, (("from") :> (4) @@ ("type") :> (2)), LAMBDA __state2:
                     /\ LET __state3 == [__state2 EXCEPT !.pc[4] = "Done"]
                        IN  /\ __clock_check(4, 0 :> 3 @@ 4 :> 4)
                            /\ __state_set(__state3))

AClient_acquireLock_11 ==
  /\ IF 5 \in DOMAIN __clock THEN __clock[5] = 0 ELSE TRUE
  /\ pc[5] = "acquireLock"
  /\ LET __state0 == __state_get
     IN  /\ __clock_check(5, 5 :> 1)
         /\ __state_set(__state0)

AClient_acquireLock_12 ==
  /\ 5 \in DOMAIN __clock /\ __clock[5] = 1
  /\ pc[5] = "acquireLock"
  /\ LET __state0 == __state_get
     IN  /\ __defns!network_write(__state0, 5, 0, (("from") :> (5) @@ ("type") :> (1)), LAMBDA __state1:
              /\ LET __state2 == [__state1 EXCEPT !.pc[5] = "criticalSection"]
                 IN  /\ __clock_check(5, 5 :> 2)
                     /\ __state_set(__state2))

AClient_criticalSection_4 ==
  /\ 5 \in DOMAIN __clock /\ __clock[5] = 2
  /\ pc[5] = "criticalSection"
  /\ LET __state0 == __state_get
     IN  /\ __defns!network_read(__state0, 5, 5, 3, LAMBDA __state1:
              /\ LET __state2 == [__state1 EXCEPT !.hasLock[5][5] = TRUE]
                 IN  /\ LET __state3 == [__state2 EXCEPT !.pc[5] = "unlock"]
                        IN  /\ __clock_check(5, 0 :> 18 @@ 4 :> 4 @@ 5 :> 3 @@ 3 :> 3 @@ 1 :> 3 @@ 2 :> 3)
                            /\ __state_set(__state3))

AClient_unlock_4 ==
  /\ 5 \in DOMAIN __clock /\ __clock[5] = 3
  /\ pc[5] = "unlock"
  /\ LET __state0 == __state_get
     IN  /\ LET __state1 == [__state0 EXCEPT !.hasLock[5][5] = FALSE]
            IN  /\ __defns!network_write(__state1, 5, 0, (("from") :> (5) @@ ("type") :> (2)), LAMBDA __state2:
                     /\ LET __state3 == [__state2 EXCEPT !.pc[5] = "Done"]
                        IN  /\ __clock_check(5, 0 :> 18 @@ 4 :> 4 @@ 5 :> 4 @@ 3 :> 3 @@ 1 :> 3 @@ 2 :> 3)
                            /\ __state_set(__state3))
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
  \/ AClient_acquireLock_9
  \/ AClient_acquireLock_10
  \/ AClient_acquireLock_11
  \/ AClient_acquireLock_12
  \/ AClient_criticalSection_0
  \/ AClient_criticalSection_1
  \/ AClient_criticalSection_2
  \/ AClient_criticalSection_3
  \/ AClient_criticalSection_4
  \/ AClient_unlock_0
  \/ AClient_unlock_1
  \/ AClient_unlock_2
  \/ AClient_unlock_3
  \/ AClient_unlock_4
  \/ AServer_serverLoop_0
  \/ AServer_serverLoop_1
  \/ AServer_serverLoop_2
  \/ AServer_serverLoop_3
  \/ AServer_serverLoop_4
  \/ AServer_serverLoop_5
  \/ AServer_serverLoop_6
  \/ AServer_serverLoop_7
  \/ AServer_serverLoop_8
  \/ AServer_serverLoop_9
  \/ AServer_serverReceive_0
  \/ AServer_serverReceive_1
  \/ AServer_serverReceive_2
  \/ AServer_serverReceive_3
  \/ AServer_serverReceive_4
  \/ AServer_serverReceive_5
  \/ AServer_serverReceive_6
  \/ AServer_serverReceive_7
  \/ AServer_serverReceive_8
  \/ AServer_serverReceive_9
  \/ AServer_serverRespond_0
  \/ AServer_serverRespond_1
  \/ AServer_serverRespond_2
  \/ AServer_serverRespond_3
  \/ AServer_serverRespond_4
  \/ AServer_serverRespond_5
  \/ AServer_serverRespond_6
  \/ AServer_serverRespond_7
  \/ AServer_serverRespond_8

RECURSIVE ClockSum(_)

ClockSum(clock__) ==
  IF   clock__ = <<>>
  THEN 0
  ELSE LET __idx == CHOOSE i \in DOMAIN clock__ : TRUE
       IN  clock__[__idx] + ClockSum([__i \in DOMAIN clock__ \ {__idx} |-> clock__[__i]])

LoopAtEnd ==
  /\ ClockSum(__clock) = 52
  /\ UNCHANGED vars

Spec ==
  /\ Init
  /\ [][Next \/ LoopAtEnd]_vars

IsRefinement == [][__instance!Next]_vars

====
