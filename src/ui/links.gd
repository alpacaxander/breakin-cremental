class_name Links
## Where the demo sends the player (docs/demo-release.md, items 2, 8 and 10; docs/business/release-and-marketing.md asks for
## the wishlist first and feedback second). The one place the URLs live. The main menu and the end screen show a
## button for each; an empty URL hides its button, so a build without a store page shows no wishlist.

const WISHLIST_URL := ""
const FEEDBACK_URL := ""


## Makes `button` open `url` in the browser, or hides it while `url` is empty.
static func wire(button: Button, url: String) -> void:
	button.visible = url != ""
	button.pressed.connect(OS.shell_open.bind(url))
