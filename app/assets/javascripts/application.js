// Feature pages: remove a user from a feature and search for a user.
// Forms and links with data-remote/data-method/data-confirm are handled by rails-ujs.

function csrfToken() {
  var meta = document.querySelector('meta[name="csrf-token"]');
  return meta ? meta.content : "";
}

function userUrl(user) {
  var feature = document.getElementById("feature").textContent;
  return "/feature/" + encodeURIComponent(feature) + "/user/" + encodeURIComponent(user);
}

function removal(element) {
  var user = element.closest(".chip").querySelector(".user").textContent;

  fetch(userUrl(user), {
    method: "DELETE",
    headers: { "X-CSRF-Token": csrfToken(), "Accept": "application/json" }
  }).then(function (response) {
    if (response.ok) {
      console.log("User deleted!");
    } else {
      console.log("Whops... Something went wrong!", response.status);
    }
  });
}

function showSearchResult(user, found) {
  var chip = document.createElement("div");
  chip.className = "chip";

  if (found) {
    var name = document.createElement("span");
    name.className = "user";
    name.textContent = user;

    var close = document.createElement("i");
    close.className = "close material-icons delete-user";
    close.textContent = "close";
    close.addEventListener("click", function () { removal(close); });

    chip.append(name, close);
  } else {
    chip.textContent = "User not found";
  }

  document.getElementById("user-list").replaceChildren(chip);
}

document.addEventListener("DOMContentLoaded", function () {
  M.AutoInit();
  M.updateTextFields();

  var searchButton = document.getElementById("search-user");
  var searchField = document.getElementById("search");
  if (!searchButton || !searchField) { return; }

  searchButton.addEventListener("click", function () {
    var user = searchField.value;
    fetch(userUrl(user), { headers: { "Accept": "application/json" } })
      .then(function (response) { showSearchResult(user, response.ok); });
  });
});
