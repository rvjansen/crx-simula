# Chapter 0. The invention of object orientation

*Simula 67 Language Reference* · [Contents](README.md) · [Index](index.md)

## The simulation problem

A customer brings a job to a print shop. The clerk puts the order in a queue. An hour later the customer telephones to change the number of copies. Which copy of the order should the clerk change?

The question sounds odd until one tries to write the program. If the clerk keeps one set of figures and the queue holds another, a change to the first may never reach the printer. We would like the clerk and the printer to have two ways of finding the same order. We would also like to describe once what it means to amend an order, whatever the number of orders in the shop.

At Norsk Regnesentral, the Norwegian Computing Center in Oslo, Kristen Nygaard approached programming from operations research. He wanted to describe systems in which many activities go on at once. Ole-Johan Dahl brought experience in building programming systems and implementing languages. In their account of the project, [Nygaard and Dahl (1978)](bibliography.md#nygaard1978) describe how the work of expressing a model and the work of running it on a computer changed each other.

Consider a description written from the point of view of one customer. Enter the shop, request service, wait, collect the work and leave. At the word *wait* the computer must be free to attend to other customers. When service becomes available it must remember both the customer's particulars and the point reached in that customer's story. A hundred customers may have reached a hundred different points in the same description.

SIMULA I gave the model builder a way to write such a description as a process. The compiler for the UNIVAC 1107 was operational in January 1965. In their contemporary account, [Dahl and Nygaard (1966)](bibliography.md#dahl1966) explain how the language extended ALGOL 60. A process could suspend its execution and later continue with its local values intact. The simulation scheduled these continuations in simulated time. A single processor could thus represent concurrent activities.

## Record handling

There was a second route to the problem of the order. A record could group the job number, quantity and promised delivery date. A reference could identify a particular record. Two references could lead to the same record even if it moved from one queue to another.

In the November 1965 *ALGOL Bulletin*, [Hoare (1965)](bibliography.md#hoare1965) published “Record Handling”. C. A. R. Hoare described record classes and the use of references to designate their members. The distinction between a record and a reference to it answers the clerk's question. Give the queue a reference to the order. A change made through the clerk's reference will then be visible through the queue's reference.

A further question concerns what different kinds of orders have in common. A bound volume needs a binding specification. A loose sheet can dispense with it. Both have a job number. Hoare's developing ideas about classes and subclasses, presented at the 1966 summer school at Villard-de-Lans and published in [Hoare (1968)](bibliography.md#hoare1968), suggested a way of describing the common fields once. The date matters here. The 1965 article and the later account mark different stages of the proposal.

## From process to object

In the autumn of 1966 Dahl and Nygaard considered what would happen if the classification of records were applied to processes. An ALGOL block could already contain procedures as well as variables and statements. If an instance of such a block could survive the call that created it, a reference could give access to its procedures as well as its data. A common prefix could supply both to a whole family of more specialised blocks.

This is the step that made the class of Simula 67 so useful outside simulation. A class describes a pattern. Each execution of a new expression creates an object with its own identity and local quantities. The statements of the class body may finish while the object remains accessible. Even an order that never suspends or resumes can use this arrangement.

The following program keeps two orders with equal quantities. The clerk takes a reference to the first order and amends it.

```simula
begin
   class Order(copies); integer copies;
   begin
      procedure add(n); integer n;
         copies := copies + n;
   end;

   ref(Order) first, second, clerk;
   first :- new Order(10);
   second :- new Order(10);
   clerk :- first;
   clerk.add(5);
   outint(first.copies, 4);
   outint(second.copies, 4);
   outimage
end
```

The two new expressions create two objects. The reference assignment creates no third order. On entry to the procedure, the name `copies` denotes the quantity in the order designated by `clerk`. The output is 15 followed by 10. Try changing just the assignment to `clerk :- second`. The output changes to 10 followed by 15. The procedure text has stayed the same.

## Extending a class

Suppose a second programmer now adds a class called BoundOrder with Order as its prefix. A BoundOrder object has the copies parameter and the add procedure. It can supply a binding specification of its own. Code that accepts a reference to Order can still handle it. As [Black (2013)](bibliography.md#black2013) points out, the Simula programmer can add a subclass without reopening the original declaration to enumerate the new alternative.

Two further language rules determine how such extensions behave. A virtual procedure allows a call through an Order reference to select a procedure supplied by BoundOrder. The statement `inner` in a prefix body determines where the statements of the more specialised body execute. One rule concerns selection at a call. The other concerns the sequence of actions during execution of the class body. The chapter on [classes](classes.md) treats them separately.

The original problem of waiting for a printer still has its place. Simula 67 supplies the scheduling facilities through the simulation environment. A programmer can use classes, references, prefixing and virtual procedures without introducing a clock. This separation is why the printing order and the working model of the entire shop can be expressed in the same language.

For the way these ideas reached IBM installations, see the implementation guide issued by [Norsk Regnesentral (1983)](bibliography.md#nr1983). The following chapters describe the facilities available in crx-simula.

---

[Previous — About This Book](about.md) · [Contents](README.md) · [Next — Chapter 1. Source Programs and Program Structure](source.md)
