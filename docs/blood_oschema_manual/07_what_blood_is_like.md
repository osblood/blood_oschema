# What Blood Is Like

> **This is a report of 28 December 2026**, of what we met while we made the generator and the first service, with the Blood of then. We did not try each point again with 0.0.29.

## What helped

| | |
|---|---|
| **Layers** | the same service is your own code, a client or something for a test. The caller does not see which. This is why client and server share all declarations |
| **`needs`** | a function says that it uses the network, the clock or files. A handler that reads files cannot hide it |
| **`fails`** | what can go wrong is in the signature, and the compiler asks what you do about it |
| **Derivers** | ordinary Blood code that runs in the compiler. One of 134 lines makes the packing for all types |
| **Speed of the compiler** | the generated types of all 59 services, 130,000 lines, are written and checked in a few seconds |
| **Small apps** | the `logs` server takes 3.6 MB of memory when it holds no entries |

## What cost time

- **A fault in the compiler.** With `provide` and `scope` in one function, `blood check` said it was good, and the build failed with `invalid BIR (rule 4)`. Two functions instead of one solved it.
- **A part of a list is a view.** To keep it you write `.clone()`.
- **Text is cut by bytes.** Cutting in the middle of an `é` stops the program.
- **A closure cannot use what is around it.** Write a function.
- **What must be closed cannot be shared as one thing.** A lock and a channel go into a layer one by one.
- **File names have a meaning.** `package.blood` makes a folder a package. So the generated files end in `_api` and `_live`.
- **A new file can only be read by its owner,** unless you open it in another way.

## The risk

Blood says itself that it is pre-alpha, and that it keeps nothing old alive. A new version can stop all of this from compiling. Its libraries for TLS are not checked by others; a service made with this does not use them, because the router does that work.

Since then our apps were made in it all the same: see [How far it is](01_the_answer.md#how-far-it-is).

**Advice:** write down the version of Blood in the repo, and move to a new one on purpose. The tests in this repo tell in a minute whether it still works.
