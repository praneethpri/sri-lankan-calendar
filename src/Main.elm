port module Main exposing (main)

import Browser
import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (onClick)

type alias Holiday =
    { day : Int, month : Int, name : String, types : String }

type alias Data =
    { year : Int, holidays : List Holiday, status : String }

type alias Flags =
    { year : Int, month : Int, day : Int, dark : Bool }

type alias Model =
    { today : Flags, year : Int, month : Int, dark : Bool, data : Data }

port loadYear : Int -> Cmd msg
port loaded : (Data -> msg) -> Sub msg
port theme : Bool -> Cmd msg
port close : () -> Cmd msg

type Msg
    = Move Int
    | Today
    | Refresh
    | Receive Data
    | Toggle
    | Close

main =
    Browser.element
        { init = \f -> ( Model f f.year f.month f.dark (Data f.year [] "Loading…"), loadYear f.year )
        , update = update
        , subscriptions = \_ -> loaded Receive
        , view = view
        }

update : Msg -> Model -> ( Model, Cmd Msg )
update msg m =
    case msg of
        Move amount ->
            let
                index = Basics.max 0 ((m.year - m.today.year) * 12 + m.month - 1 + amount)
                y = m.today.year + index // 12
                next = { m | year = y, month = modBy 12 index + 1 }
            in
            if y == m.year then
                ( next, Cmd.none )
            else
                ( { next | data = Data y [] "Loading…" }, loadYear y )

        Today ->
            update (Move ((m.today.year - m.year) * 12 + m.today.month - m.month)) m

        Refresh ->
            ( { m | data = Data m.year m.data.holidays "Refreshing…" }, loadYear m.year )

        Receive data ->
            ( if data.year == m.year then { m | data = data } else m, Cmd.none )

        Toggle ->
            ( { m | dark = not m.dark }, theme (not m.dark) )

        Close ->
            ( m, close () )

control label icon msg off =
    button [ title label, attribute "aria-label" label, onClick msg, disabled off ]
        [ span [ class ("icon " ++ icon) ] [] ]

view : Model -> Html Msg
view m =
    let
        y = m.year
        leap = modBy 4 y == 0 && (modBy 100 y /= 0 || modBy 400 y == 0)
        lengths = [31, if leap then 29 else 28,31,30,31,30,31,31,30,31,30,31]
        before = List.sum (List.take (m.month - 1) lengths)
        count = List.sum (List.take m.month lengths) - before
        p = y - 1
        offset = modBy 7 (p + p // 4 - p // 100 + p // 400 + before)
        month = List.drop (m.month - 1) (String.words "January February March April May June July August September October November December") |> List.head |> Maybe.withDefault ""
        first = y == m.today.year
        nav label value amount locked =
            div [ class label ]
                [ control ("Previous " ++ label) "left" (Move -amount) locked
                , strong [] [ text value ]
                , control ("Next " ++ label) "right" (Move amount) False
                ]
        cell index =
            let
                d = index - offset + 1
                hits = List.filter (\h -> h.month == m.month && h.day == d) m.data.holidays
                current = first && m.month == m.today.month && d == m.today.day
                col = modBy 7 index
                tip h = div [] [ b [] [ text h.name ], small [] [ text h.types ] ]
            in
            if d < 1 || d > count then
                div [ class "blank" ] []
            else
                div ([ classList [("day",True),("holiday",hits /= []),("current",current),("west",col < 2),("east",col > 4),("below",index < 14)] ]
                    ++ (if hits == [] then [] else [ tabindex 0 ]))
                    [ span [] [ text (String.fromInt d) ]
                    , if hits == [] then text "" else div [ class "tip" ] (List.map tip hits)
                    ]
    in
    main_ [ class (if m.dark then "dark" else "light") ]
        [ header [ attribute "data-tauri-drag-region" "" ]
            [ img [ src "icon.svg", alt "" ] []
            , text "Sri Lankan Calendar"
            , control "Reload holidays" "reload" Refresh (m.data.status == "Refreshing…")
            , control (if m.dark then "Light mode" else "Dark mode") (if m.dark then "sun" else "moon") Toggle False
            , control "Close" "close" Close False
            ]
        , section []
            [ article []
                [ nav "year" (String.fromInt y) 12 first
                , nav "month" month 1 (first && m.month == 1)
                ]
            , div [ class "week" ] (List.map (\s -> div [] [ text s ]) (String.words "Mon Tue Wed Thu Fri Sat Sun"))
            , div [ class "grid" ] (List.map cell (List.range 0 (Basics.max 35 (((offset + count + 6) // 7) * 7) - 1)))
            , footer []
                [ button [ onClick Today ] [ span [ class "icon target" ] [], text "Today" ]
                , small [ attribute "aria-live" "polite" ] [ text m.data.status ]
                , span [ class "key" ] [ text "Holiday" ]
                ]
            ]
        ]
