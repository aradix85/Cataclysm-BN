#pragma once

#include <memory>
#include <string>
#include <vector>

/**
 * The way out to the screen reader. Speech and braille always get the same text.
 */
namespace tts
{

class sink
{
    public:
        virtual ~sink() = default;
        virtual void output( const std::string &text ) = 0;
};

/** What a test listens with, and what a test binary uses by itself, so that no test speaks. */
class recording_sink : public sink
{
    public:
        void output( const std::string &text ) override {
            said_.push_back( text );
        }
        const std::vector<std::string> &said() const {
            return said_;
        }

    private:
        std::vector<std::string> said_;
};

void output( const std::string &text );

/** Puts another way out in place, or the usual one for nullptr. Gives back the previous one. */
std::unique_ptr<sink> set( std::unique_ptr<sink> s );

} // namespace tts
