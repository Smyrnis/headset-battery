// Prints the battery of a Corsair Virtuoso XT for the Plasma widget in plasmoid/:
// "PERCENT CHARGING" (for example "40 1"), or "off".

package main

import "fmt"

func main() {
	fmt.Println(readBattery())
}
