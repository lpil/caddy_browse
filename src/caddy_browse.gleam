import gleam/dynamic/decode
import gleam/http/request.{type Request, Request}
import gleam/http/response.{type Response}
import gleam/json
import gleam/option
import gleam/time/timestamp

pub type BrowseData {
  Listing(files: List(File))
}

pub type File {
  File(
    name: String,
    size: Int,
    url: String,
    modification_time: timestamp.Timestamp,
    mode: Int,
    is_directory: Bool,
    is_symlink: Bool,
  )
}

pub type Direction {
  Ascending
  Descending
}

fn file_decoder() -> decode.Decoder(File) {
  use name <- decode.field("name", decode.string)
  use size <- decode.field("size", decode.int)
  use url <- decode.field("url", decode.string)
  use modification_time <- decode.field("mod_time", timestamp_decoder())
  use mode <- decode.field("mode", decode.int)
  use is_directory <- decode.field("is_dir", decode.bool)
  use is_symlink <- decode.field("is_symlink", decode.bool)
  decode.success(File(
    name:,
    size:,
    url:,
    modification_time:,
    mode:,
    is_directory:,
    is_symlink:,
  ))
}

fn timestamp_decoder() -> decode.Decoder(timestamp.Timestamp) {
  use time <- decode.then(decode.string)
  case timestamp.parse_rfc3339(time) {
    Ok(timestamp) -> decode.success(timestamp)
    Error(_) -> decode.failure(timestamp.unix_epoch, "Datetime")
  }
}

pub type BrowseError {
  UnexpectedStatus
  UnexpectedBody(json.DecodeError)
}

fn direction_parameter(direction: Direction) -> String {
  case direction {
    Ascending -> "order=asc"
    Descending -> "order=desc"
  }
}

/// Update a request to the Caddy file server's browse directory to set the
/// `accept` header to `application/json`, so it can be parsed by the
/// `response` function.
///
/// ```gleam
/// let assert Ok(request) = request.to("https://example.com/some/path")
/// let request = caddy_browse.request(request)
/// your_http_client.send(request)
/// ```
///
pub fn request(req: Request(anything)) -> Request(anything) {
  request.set_header(req, "accept", "application/json")
}

/// Update a request to the Caddy file server's browse directory to set the
/// `accept` header to `application/json` (so it can be parsed by the
/// `response` function) and setting the listed files to be ordered by their
/// type (file or directory) and then their name.
///
/// ```gleam
/// let assert Ok(request) = request.to("https://example.com/some/path")
/// let request = caddy_browse.sort_by_type_then_name(request)
/// your_http_client.send(request)
/// ```
///
pub fn sort_by_type_then_name(
  req: Request(anything),
  direction: Direction,
) -> Request(anything) {
  let query = "sort=namedirfirst&" <> direction_parameter(direction)
  Request(..req, query: option.Some(query))
  |> request
}

/// Update a request to the Caddy file server's browse directory to set the
/// `accept` header to `application/json` (so it can be parsed by the
/// `response` function) and setting the listed files to be ordered by their
/// name.
///
/// ```gleam
/// let assert Ok(request) = request.to("https://example.com/some/path")
/// let request = caddy_browse.sort_by_name(request)
/// your_http_client.send(request)
/// ```
///
pub fn sort_by_name(
  req: Request(anything),
  direction: Direction,
) -> Request(anything) {
  let query = "sort=name&" <> direction_parameter(direction)
  Request(..req, query: option.Some(query))
  |> request
}

/// Update a request to the Caddy file server's browse directory to set the
/// `accept` header to `application/json` (so it can be parsed by the
/// `response` function) and setting the listed files to be ordered by their
/// size.
///
/// ```gleam
/// let assert Ok(request) = request.to("https://example.com/some/path")
/// let request = caddy_browse.sort_by_size(request)
/// your_http_client.send(request)
/// ```
///
pub fn sort_by_size(
  req: Request(anything),
  direction: Direction,
) -> Request(anything) {
  let query = "sort=size&" <> direction_parameter(direction)
  Request(..req, query: option.Some(query))
  |> request
}

/// Update a request to the Caddy file server's browse directory to set the
/// `accept` header to `application/json` (so it can be parsed by the
/// `response` function) and setting the listed files to be ordered by their
/// modification time.
///
/// ```gleam
/// let assert Ok(request) = request.to("https://example.com/some/path")
/// let request = caddy_browse.sort_by_modification_time(request)
/// your_http_client.send(request)
/// ```
///
pub fn sort_by_modification_time(
  req: Request(anything),
  direction: Direction,
) -> Request(anything) {
  let query = "sort=time&" <> direction_parameter(direction)
  Request(..req, query: option.Some(query))
  |> request
}

/// Decode a response returned by the Caddy file server's browse directory
/// listing.
///
pub fn response(response: Response(String)) -> Result(BrowseData, BrowseError) {
  case response.status {
    200 ->
      case json.parse(response.body, decode.list(file_decoder())) {
        Ok(files) -> Ok(Listing(files))
        Error(error) -> Error(UnexpectedBody(error))
      }
    _ -> Error(UnexpectedStatus)
  }
}
