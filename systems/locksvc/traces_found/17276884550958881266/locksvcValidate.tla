---- MODULE locksvcValidate ----
EXTENDS IOUtils, Naturals, FiniteSetsExt, Sequences, TLC, Bags, FiniteSets, Integers

__all_strings == IODeserialize("locksvcAllStrings.bin", FALSE)

CONSTANT defaultInitValue, NumClients

\* Additional defns start
AServer_network_read(__state0, self, __idx0, __value, __rest(_)) ==
  /\ (BagCardinality(((__state0)["network"])[__idx0])) > (0)
  /\ \E readMsg \in BagToSet(((__state0)["network"])[__idx0]) :
      LET __state1 == [__state0 EXCEPT !.network[__idx0] = (((__state0)["network"])[__idx0]) (-) (SetToBag({readMsg}))]
      IN  /\ readMsg = __value
          /\ __rest(__state1)

AServer_network_write(__state0, self, __idx0, __value, __rest(_)) ==
  LET __state1 == [__state0 EXCEPT !.network[__idx0] = (((__state0)["network"])[__idx0]) (+) (SetToBag({__value}))]
  IN  /\ __rest(__state1)
AClient_network_read(__state0, self, __idx0, __value, __rest(_)) ==
  /\ (BagCardinality(((__state0)["network"])[__idx0])) > (0)
  /\ \E readMsg \in BagToSet(((__state0)["network"])[__idx0]) :
      LET __state1 == [__state0 EXCEPT !.network[__idx0] = (((__state0)["network"])[__idx0]) (-) (SetToBag({readMsg}))]
      IN  /\ readMsg = __value
          /\ __rest(__state1)

AClient_network_write(__state0, self, __idx0, __value, __rest(_)) ==
  LET __state1 == [__state0 EXCEPT !.network[__idx0] = (((__state0)["network"])[__idx0]) (+) (SetToBag({__value}))]
  IN  /\ __rest(__state1)
\* Additional defns end

VARIABLES __action, __clock, hasLock, msg, network, pc, q

vars == <<__action, __clock, hasLock, msg, network, pc, q>>
__user_vars == <<hasLock, msg, network, pc, q>>

__clock_at(__clk, __idx) ==
  IF __idx \in DOMAIN __clk
  THEN __clk[__idx]
  ELSE 0

__records == IODeserialize("locksvcValidateData.bin", FALSE)

__clock_check(self, __commit(_)) ==
  LET __idx == __clock_at(__clock, self) + 1
      __updated_clock == (self :> __idx) @@ __clock \* this way round!
      __next_clock == __records[self][__idx].clock
  IN  /\ __idx \in DOMAIN __records[self]
      /\ __updated_clock[self] = __next_clock[self]
      /\ \A __i \in DOMAIN __next_clock :
           __next_clock[__i] <= __clock_at(__updated_clock, __i)
      /\ __commit(__updated_clock)

__state_get == [
  hasLock |-> hasLock, 
  msg |-> msg, 
  network |-> network, 
  pc |-> pc, 
  q |-> q]

__state_set(__state_prime) ==
  /\ hasLock' = __state_prime.hasLock
  /\ msg' = __state_prime.msg
  /\ network' = __state_prime.network
  /\ pc' = __state_prime.pc
  /\ q' = __state_prime.q

__instance == INSTANCE locksvc

__Init ==
  /\ __instance!Init
  /\ __clock = <<>>
  /\ __action = <<>>

AServer_serverLoop_0(self, __commit(_, _)) ==
  (__clock_at(__clock, self) + 1) \in DOMAIN __records[self] /\
  LET __state0 == __state_get
      __record == __records[self][__clock_at(__clock, self) + 1]
      __elems == __record.elems
  IN  /\ pc[self] = "serverLoop"
      /\ __record.pc = "serverLoop"
      /\ Len(__elems) = 1
      /\ \lnot __record.isAbort
      /\ __elems[1].name = ".pc"
      /\ LET __state1 == [__state0 EXCEPT !.pc[self] = "serverReceive"]
         IN  /\ __commit(__state1, __record)

AClient_acquireLock_0(self, __commit(_, _)) ==
  (__clock_at(__clock, self) + 1) \in DOMAIN __records[self] /\
  LET __state0 == __state_get
      __record == __records[self][__clock_at(__clock, self) + 1]
      __elems == __record.elems
  IN  /\ pc[self] = "acquireLock"
      /\ __record.pc = "acquireLock"
      /\ Len(__elems) = 0
      /\ __record.isAbort
      /\ __commit(__state0, __record)

AClient_acquireLock_1(self, __commit(_, _)) ==
  (__clock_at(__clock, self) + 1) \in DOMAIN __records[self] /\
  LET __state0 == __state_get
      __record == __records[self][__clock_at(__clock, self) + 1]
      __elems == __record.elems
  IN  /\ pc[self] = "acquireLock"
      /\ __record.pc = "acquireLock"
      /\ Len(__elems) = 2
      /\ \lnot __record.isAbort
      /\ __elems[1].name = "AClient.network"
      /\ AClient_network_write(__state0, self, __elems[1].indices[1], __elems[1].value, LAMBDA __state1:
           /\ __elems[2].name = ".pc"
           /\ LET __state2 == [__state1 EXCEPT !.pc[self] = "criticalSection"]
              IN  /\ __commit(__state2, __record))
__self_values == {0, 1, 2, 3, 4, 5}

__Next_self(self, __commit(_, _)) ==
  \/ AClient_acquireLock_0(self, __commit)
  \/ AClient_acquireLock_1(self, __commit)
  \/ AServer_serverLoop_0(self, __commit)

__Next ==
  \E self \in __self_values :
    /\ __clock_check(self, LAMBDA __clk : __clock' = __clk)
    /\ __Next_self(self, LAMBDA __state, __record :
        /\ __action' = __record
        /\ __state_set(__state))

__dbg_alias == [
  __action |-> __action,
  __clock |-> __clock,
  hasLock |-> hasLock,
  msg |-> msg,
  network |-> network,
  pc |-> pc,
  q |-> q,
  __dbg_alias |-> [self \in __self_values |->
    IF   __clock_at(__clock, self) + 1 \in DOMAIN __records[self]
    THEN LET __rec == __records[self][__clock_at(__clock, self) + 1]
         IN  __rec @@ [
           depends_on |-> { __i \in __self_values :
             /\ __i # self
             /\ __clock_at(__rec.clock, __i) > __clock_at(__clock, __i)
           }
         ]
    ELSE <<>>
  ]
]

__LoopAtEnd ==
  /\ \A self \in __self_values :
    __clock_at(__clock, self) = Len(__records[self])
  /\ UNCHANGED vars

__TerminateAtEnd ==
  [][__LoopAtEnd => TLCSet("exit", TRUE)]_vars

__Spec ==
  /\ __Init
  /\ [][__Next \/ __LoopAtEnd]_vars

__Stuttering ==
  /\ __clock' # __clock
  /\ UNCHANGED __user_vars

__IsRefinement == [][__instance!Next \/ __Stuttering]_vars

__progress_inv_0 ==
  __clock_check(0, LAMBDA _a : TRUE) => __Next_self(0, LAMBDA _a, _b : TRUE)

__progress_inv_1 ==
  __clock_check(1, LAMBDA _a : TRUE) => __Next_self(1, LAMBDA _a, _b : TRUE)

__progress_inv_2 ==
  __clock_check(2, LAMBDA _a : TRUE) => __Next_self(2, LAMBDA _a, _b : TRUE)

__progress_inv_3 ==
  __clock_check(3, LAMBDA _a : TRUE) => __Next_self(3, LAMBDA _a, _b : TRUE)

__progress_inv_4 ==
  __clock_check(4, LAMBDA _a : TRUE) => __Next_self(4, LAMBDA _a, _b : TRUE)

__progress_inv_5 ==
  __clock_check(5, LAMBDA _a : TRUE) => __Next_self(5, LAMBDA _a, _b : TRUE)

====
