// Where this site's root is, whichever page this runs on.
var root = document.currentScript.src.replace(/site\.js.*$/, "");

// Links from when everything was one page, such as #search, go to that extra's page.
function followOldLink() {
  var card = location.hash && document.getElementById(location.hash.slice(1));
  if (card && card.classList.contains("extra")) location.replace(card.href);
}
followOldLink();
addEventListener("hashchange", followOldLink);

// Both ways to install name what is picked.
var picks = document.querySelector(".picks");
if (picks) {
  var packages = document.getElementById("packages"), script = document.getElementById("script");
  var scriptAlone = script.textContent.replace(/ -s .*/, "");
  var update = function () {
    var picked = Array.from(picks.querySelectorAll(":checked"));
    packages.textContent = picked.length
      ? "sudo apt install " + picked.map(function (box) { return box.dataset.package; }).join(" ")
      : "# Nothing is picked";
    // With no names, the script asks.
    script.textContent = scriptAlone + (picked.length ? " -s " + picked.map(function (box) { return box.value; }).join(" ") : "");
  };
  picks.addEventListener("change", update);
  update(); // a browser may restore the boxes on reload
}

document.querySelectorAll(".copy").forEach(function (button) {
  button.addEventListener("click", function () {
    var pre = button.closest(".term").querySelector("pre");
    navigator.clipboard.writeText(pre.textContent.trim()).then(function () {
      button.textContent = "Copied";
      setTimeout(function () { button.textContent = "Copy"; }, 1500);
    }, function () { getSelection().selectAllChildren(pre); });
  });
});

// The package's current version, read from this repository's own index. The pool keeps
// three versions of each; the build timestamp in the version sorts as text.
var version = document.querySelector("[data-version]");
if (version) {
  fetch(root + "dists/noble/main/binary-amd64/Packages").then(function (r) {
    return r.ok ? r.text() : "";
  }).then(function (text) {
    var newest = "";
    text.split(/\n\n+/).forEach(function (stanza) {
      var pkg = /^Package: (.+)$/m.exec(stanza), ver = /^Version: (.+)$/m.exec(stanza);
      if (pkg && ver && pkg[1] === version.dataset.version && ver[1] > newest) newest = ver[1];
    });
    if (newest) version.textContent = " · version " + newest.replace(/\+.*$/, "");
  }).catch(function () {});
}
