# Digital Audio Signal Processing and Synthesis

**UJM** 2026-2027 – **DIGICREA** (1), **CCNT** (3) – Pierre Cochard (INSA Lyon, Inria, Emeraude)

Slides: <https://pchdev.github.io/ujm-dsp/>

## Evaluation: your project

- An **individual project** of your choice, in **Faust** or **C++**, for the **target** you want: VST plug-in, Max, standalone app, Web, etc.
- Send your **code** and a **description** of your project by e-mail to **[pierre.cochard@insa-lyon.fr](mailto:pierre.cochard@insa-lyon.fr)** **before January 1st, 2027**.
- Your code should be **clear**, **organized** and **documented**. Your `.dsp` file should follow the **template** below.
- Questions? Send me an **e-mail**, or have a look at:
  - the [Faust manual](https://faustdoc.grame.fr/manual/introduction/)
  - the [Faust syntax documentation](https://faustdoc.grame.fr/manual/syntax/#faust-syntax)
  - the [Faust libraries documentation](https://faustlibraries.grame.fr/libs/)
  - the [Faust Discord](https://discord.gg/qPPcXzJdmR), to ask the community

### Template: `my-project.dsp`

```faust
import("stdfaust.lib");
declare author "Pierre Cochard";
// Name of the project: Analog synthesizer
// Description of the project:
// Emulation of the Prophet-3 synthesizer.
// It should be exported as a VST instrument.
// MIDI Notes should be sent from enclosed Max patch
// etc.

my_faust_code = ...;
process = my_faust_code;
```

## Evaluation: criteria

1. **Originality, authenticity, risk taking**: the project is innovative, proposes something different, or is tied to your personal background.
2. **Clarity**: the presentation is clear, the code is documented and easy to follow.
3. **Technicity**: the language features you used.
4. **Playability**: the project is easy to play with, has a good choice of controls and a clear interface.
5. **Sound quality**: the quality of the effect or of the synthesis.
