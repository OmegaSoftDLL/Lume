# 53. HTML made by a server

A template is a function. Its parameters are what it shows, so the compiler checks them; what it answers is a tree of nodes, and the text of
the page is written from the tree by one function, which knows what each place is. There is nothing to remember to escape.

```
use std/httpd
use std/html

fn row(o) = h_tr([], [h_td([], [h_text(o.item)]),
                      h_td([], [h_text(str(o.qty))]),
                      h_td([], [h_a([h_href("/orders/" + str(o.id))], [h_text("open")])])])
fn orders(who, os) =
    html_page({html_head("Orders of " + who) with css: ["/app.css"]},
        [h_h1([], [h_text("Orders of " + who)]),
         html_when(os == Nil, h_p([], [h_text("Nothing yet.")])),
         h_table([], html_each(os, row)),
         h_form([h_attr("method", "post"), h_post("/orders")],
             [h_label([h_for("item")], [h_text("Item")]), h_input([h_id("item"), h_name("item")]), h_button([], [h_text("Add")])])])

let routes = [httpd_route("GET", "/", fn(q) => httpd_html(200, orders("Ana <3", [{id: 7, item: "bread & butter", qty: 2}])))]
print httpd_run(httpd_options("127.0.0.1", 8080), httpd_app(routes, Nil))
```

`o.itme` or `h_tabel(..)` does not compile. The nodes are those of `std/web` ([docs/48](48-web.md)), so one function can be the page the
server sends and the view that goes on living in the browser.

## What each place does with a value

| The place | What is written |
|---|---|
| a text, an attribute, the title, a `textarea` | the characters, escaped: the page shows exactly the text |
| an address (`href`, `src`, `action` ...) | the same; one that runs a program (`javascript:`, `vbscript:`, `data:` but for pictures, sound and fonts) becomes `about:invalid#refused`, however it is spelled |
| `h_css([{k:, v:}])` | a value that could be more than a value (`;`, `url(`, a quote) is left out |
| the text of a `script` or a `style` | as it is, but it cannot end the element nor begin a comment |
| `html_data(id, v)` | a value of `std/json` for a script: `JSON.parse(document.getElementById(id).textContent)` |
| the name of an element or an attribute | the program stops on one that is not a name, on an event (`onclick`) and on `srcdoc` |
| `h_trusted(html)` | HTML, as it is: the one door, with a name that is easy to look for |

`html_csp(nonce)` is the header that makes the browser refuse every script but those of the site:

```
fn home(q) =
    let n = html_nonce() in
    httpd_with(httpd_html(200, html_page({html_head("Shop") with js: ["/app.js"], nonce: n}, body())), "Content-Security-Policy", html_csp(n))
```

## Not judged here

Where a script or a frame comes from: `h_src` of a `script` with an address a person wrote gives that person the page. The text of a script
of yours with a value glued into it: pass the value with `html_data`. `h_style(text)` writes the text: use `h_css` for what a person chose.

`scripts/html_selftest.src` puts hostile texts in all of these places and has real browsers read the pages.
