import caddy_browse
import gleam/http/response.{Response}
import gleam/time/calendar
import gleam/time/timestamp
import gleeunit

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn response_test() {
  let body =
    "[
    {
        \"name\": \"two.txt\",
        \"size\": 4,
        \"url\": \"./two.txt\",
        \"mod_time\": \"2026-08-15T18:35:35.874614431Z\",
        \"mode\": 420,
        \"is_dir\": false,
        \"is_symlink\": false
    },
    {
        \"name\": \"three.txt\",
        \"size\": 6,
        \"url\": \"./three.txt\",
        \"mod_time\": \"2026-08-15T18:35:32.61904794Z\",
        \"mode\": 420,
        \"is_dir\": false,
        \"is_symlink\": false
    }
]"
  let headers = [
    #("content-length", "275"),
    #("content-type", "application/json; charset=utf-8"),
    #("date", "Sat, 15 Aug 2026 18:43:35 GMT"),
    #("last-modified", "Sat, 15 Aug 2026 18:35:35 GMT"),
    #("server", "Caddy"),
    #("set-cookie", "sort=name; HttpOnly; SameSite=Lax"),
    #("set-cookie", "order=desc; HttpOnly; SameSite=Lax"),
    #("vary", "Accept, Accept-Encoding"),
  ]
  let response = Response(status: 200, headers:, body:)

  let assert Ok(caddy_browse.Listing(files: [file1, file2])) =
    caddy_browse.response(response)

  assert file1
    == caddy_browse.File(
      name: "two.txt",
      size: 4,
      url: "./two.txt",
      modification_time: timestamp.from_calendar(
        calendar.Date(2026, calendar.August, 15),
        calendar.TimeOfDay(18, 35, 35, 874_614_431),
        calendar.utc_offset,
      ),
      mode: 420,
      is_directory: False,
      is_symlink: False,
    )

  assert file2
    == caddy_browse.File(
      name: "three.txt",
      size: 6,
      url: "./three.txt",
      modification_time: timestamp.from_calendar(
        calendar.Date(2026, calendar.August, 15),
        calendar.TimeOfDay(18, 35, 32, 619_047_940),
        calendar.utc_offset,
      ),
      mode: 420,
      is_directory: False,
      is_symlink: False,
    )
}
