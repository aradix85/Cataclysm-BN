#include "catalua_bindings.h"

#include "access_places.h"
#include "access_zone.h"
#include "avatar.h"
#include "catalua_bindings_utils.h"
#include "catalua_luna.h"
#include "catalua_luna_doc.h"
#include "character.h"
#include "creature.h"
#include "map/lightmap.h"
#include "map/map.h"
#include "map/mapdata.h"
#include "sounds.h"

// What the character can perceive, as the game's own look-around window decides it.

namespace cata::detail
{

void reg_perception( sol::state &lua )
{
    luna::userlib lib = luna::begin_lib( lua, "perception" );

    DOC( "Move cost of a map square, counting terrain, furniture and any vehicle. "
         "0 means impassable. This is what the game shows as 'Impassable' or 'Move cost: N'." );
    luna::set_fx( lib, "move_cost_at", []( const tripoint_bub_ms & p ) -> int {
        return get_map().move_cost( p );
    } );

    DOC( "What is heard from a map square, as a sentence. Empty when nothing was heard there. "
         "A sound is perceivable with no line of sight at all, so it is the one channel that "
         "reaches through walls." );
    luna::set_fx( lib, "sound_at", []( const tripoint_bub_ms & p ) -> std::string {
        return sounds::sound_at( p );
    } );

    DOC( "Whether the character sees this creature, as the game decides it for the look-around "
         "panel. False for a creature on a square in plain sight that is hidden from her: "
         "camouflaged beyond her spotting range, in cover, digging, under water." );
    luna::set_fx( lib, "sees_creature",
    []( const Character & who, const Creature & critter ) -> bool {
        return who.sees( critter );
    } );

    DOC( "Whether the character detects this creature by infrared -- body heat through "
         "darkness, and through walls for some sensors. True while ordinary sight fails." );
    luna::set_fx( lib, "sees_with_infrared",
    []( const Character & who, const Creature & critter ) -> bool {
        return who.sees_with_infrared( critter );
    } );

    DOC( "Whether the character detects this creature by a special sense: electroreception, "
         "ground sonar, eyebot marking, antennae. Several of these reach through walls." );
    luna::set_fx( lib, "sees_with_specials",
    []( const Character & who, const Creature & critter ) -> bool {
        // Upstream answers with which sense reached the creature rather than
        // whether one did; a null id is "none of them". The layer asks the
        // yes-or-no question, since what such a creature reads like is the
        // game's own wording through `describe_specials` either way.
        return !who.sees_with_specials( critter ).is_null();
    } );

    DOC( "How a creature detected by infrared reads, as the game itself words it." );
    luna::set_fx( lib, "describe_infrared", []( const Creature & critter ) -> std::vector<std::string> {
        std::vector<std::string> buf;
        critter.describe_infrared( buf );
        return buf;
    } );

    DOC( "How a creature detected by a special sense reads, as the game itself words it." );
    luna::set_fx( lib, "describe_specials", []( const Creature & critter ) -> std::vector<std::string> {
        std::vector<std::string> buf;
        critter.describe_specials( buf );
        return buf;
    } );

    DOC( "Name of the region a map square belongs to -- 'overgrown cabin', 'forest'. This is the "
         "area name the game's own look-around window prints above a square, and it is reachable "
         "no other way from script: the overmap terrain's id is bound and the terrain itself is "
         "not." );
    luna::set_fx( lib, "area_name_at", []( const tripoint_bub_ms & p ) -> std::string {
        return cata::access::area_name_at( p );
    } );

    DOC( "The place the character is standing in, as a whole: its name, its size in region "
         "tiles, how far it runs from her in each direction, and how far she has already been. "
         "The difference between the last two is the part of it she has never seen, which is "
         "the one thing here no screen in the game answers. Returns a table with `name`, "
         "`tiles_wide`, `tiles_high`, `reach_north`/`east`/`south`/`west` and the matching "
         "`seen_*`, all in steps." );
    luna::set_fx( lib, "zone_around_player", []( sol::this_state s ) -> sol::table {
        const cata::access::zone_report zone = cata::access::zone_around_player();

        sol::state_view lua( s );
        sol::table out = lua.create_table( 0, 11 );
        out["name"] = zone.name;
        out["tiles_wide"] = zone.tiles_wide;
        out["tiles_high"] = zone.tiles_high;
        out["reach_north"] = zone.reach_north;
        out["reach_east"] = zone.reach_east;
        out["reach_south"] = zone.reach_south;
        out["reach_west"] = zone.reach_west;
        out["seen_north"] = zone.seen_north;
        out["seen_east"] = zone.seen_east;
        out["seen_south"] = zone.seen_south;
        out["seen_west"] = zone.seen_west;
        return out;
    } );

    DOC( "Whether the character knows a map square at all: either she can see it now, or she "
         "has seen it before and the map memory kept it. This is the honest filter for anything "
         "that reports what is out there -- without it a layer would answer about a staircase "
         "behind a wall in a room nobody has entered, which no player with sight can do." );
    luna::set_fx( lib, "knows_square", []( const tripoint_bub_ms & p ) -> bool {
        return cata::access::knows_square( p );
    } );

    DOC( "Whether a map square is unlit, by the same threshold the game itself uses to decide "
         "that light has run out. This is about the world rather than about her eyes, and it "
         "is the reason a report stops where it does: in the dark she knows nothing beyond "
         "her own square, which a sighted player reads off a black screen in one glance." );
    luna::set_fx( lib, "is_unlit_at", []( const tripoint_bub_ms & p ) -> bool {
        return get_map().ambient_light_at( p ) < LIGHT_AMBIENT_LOW;
    } );

    DOC( "Every way out of the place she is standing in that she knows of, nearest first: "
         "doors, staircases, anything the game marks as leading elsewhere. Each is a table with "
         "`name`, `kind` (`door`, `up` or `down`) and `dx`/`dy` from her. Known means seen now or "
         "remembered from before -- what is on the map and has never been seen is left out." );
    luna::set_fx( lib, "exits_in_zone", []( sol::this_state s ) -> sol::table {
        const std::vector<cata::access::zone_exit> exits = cata::access::exits_in_zone();

        sol::state_view lua( s );
        sol::table out = lua.create_table( static_cast<int>( exits.size() ), 0 );
        for( size_t i = 0; i < exits.size(); ++i ) {
            sol::table row = lua.create_table( 0, 4 );
            row["name"] = exits[i].name;
            row["kind"] = exits[i].kind;
            row["dx"] = exits[i].dx;
            row["dy"] = exits[i].dy;
            out[i + 1] = row;
        }
        return out;
    } );

    DOC( "What kinds of place she knows about around her, nearest first: each a table with "
         "`name`, `count` and `dx`/`dy` to the nearest one, in region tiles. Counts only tiles "
         "the overmap marks as seen, and looks as far as the game's own search does. This is "
         "that search inverted -- searching needs a name typed, and a name cannot be typed by "
         "someone who has never been told the place exists." );
    luna::set_fx( lib, "known_places", []( sol::this_state s ) -> sol::table {
        const std::vector<cata::access::known_place> places = cata::access::known_places();

        sol::state_view lua( s );
        sol::table out = lua.create_table( static_cast<int>( places.size() ), 0 );
        for( size_t i = 0; i < places.size(); ++i ) {
            sol::table row = lua.create_table( 0, 4 );
            row["name"] = places[i].name;
            row["count"] = places[i].count;
            row["dx"] = places[i].dx;
            row["dy"] = places[i].dy;
            out[i + 1] = row;
        }
        return out;
    } );

    luna::finalize_lib( lib );
}

} // namespace cata::detail
