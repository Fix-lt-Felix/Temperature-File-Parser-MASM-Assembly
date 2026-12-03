# Temperature File Parser – MASM Assembly

## Project Description

This project is a MASM assembly language program that reads temperature measurements from a text file, converts the ASCII-formatted values into signed integers, and displays the measurements in reverse order.

The program reinforces the use of string primitive instructions, low-level input/output procedures, macros, and stack-based parameter passing. It uses the Irvine32 library for file operations and console input/output.

## Program Features

The program implements three input/output macros and two procedures.

### Macros

- **`mGetString`**: Displays a prompt and reads a string entered by the user using Irvine's `ReadString` procedure.
- **`mDisplayString`**: Displays a string stored at a specified memory location using `WriteString`.
- **`mDisplayChar`**: Displays an individual ASCII character using `WriteChar`.

### Procedures

- **`ParseTempsFromString`**: Accepts a reference to a buffer containing ASCII-formatted temperature readings and converts the values into signed 32-bit integers. The converted values are stored in an SDWORD array.
- **`WriteTempsReverse`**: Accepts an SDWORD temperature array and displays its values in reverse order, separated by the specified delimiter.

## Program Requirements

- Reads the input filename from the user.
- Opens and reads temperature measurements from a text file.
- Parses the first line of temperature readings.
- Supports both positive and negative temperature values.
- Converts ASCII-formatted numbers into signed integers using string primitive instructions.
- Stores converted values in an SDWORD array.
- Displays the temperatures in reverse order.
- Uses stack-based parameter passing with the STDCALL calling convention.
- Saves and restores registers used by procedures and macros.

## Input File Format

The input file contains ASCII-formatted integer temperature readings separated by a single-character delimiter.

Each line contains 24 temperature measurements by default. The final temperature on each line is also followed by a delimiter.

Example (`temps.txt`):

```text
12,-5,23,18,-10,0,15,20,-3,8,14,25,30,-7,11,19,22,-1,5,16,28,9,-4,13,
```

**Note:** The program processes the first line of temperature measurements.

## Configuration

The program uses the following constants:

| Constant | Default Value | Description |
|---|---|---|
| `TEMPS_PER_DAY` | 24 | Number of temperature readings per line |
| `DELIMITER` | `,` | Character separating temperature readings |

The delimiter can be changed to another single-character delimiter, such as a space, for testing purposes.

## How to Run

1. Open the project in Visual Studio with MASM and the Irvine32 library configured.
2. Ensure the input temperature file is accessible from the program's working directory.
3. Assemble and run the program.
4. When prompted, enter the name of the input file (for example, `temps.txt`).
5. The program reads the file, parses the first line, and displays the temperature measurements in reverse order.

## Example Output

Given the example input above, the program should display:

```text
13,-4,9,28,16,5,-1,22,19,11,-7,30,25,14,8,-3,20,15,0,-10,18,23,-5,12
```

## Technologies and Tools

- MASM (Microsoft Macro Assembler)
- Irvine32 Assembly Library
- Visual Studio
- x86 Assembly Language

## Learning Objectives

This project demonstrates the ability to:

- Implement and use assembly language macros.
- Design low-level input/output procedures.
- Process strings using `LODSB` and other string primitive instructions.
- Convert ASCII-formatted signed integers into numeric representations.
- Pass procedure parameters through the runtime stack.
- Apply the STDCALL calling convention.
- Work with file input/output operations in assembly language.
