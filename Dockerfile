FROM ruby:3.3.14

RUN apt-get update -qq && apt-get install -y postgresql-client python3-full
RUN python3 -m venv /opt/apprise && /opt/apprise/bin/pip install apprise && ln -s /opt/apprise/bin/apprise /usr/bin/apprise

WORKDIR /app
ENV RAILS_ENV=production
ENV RAILS_LOG_TO_STDOUT=true
ENV RAILS_SERVE_STATIC_FILES=true
ENV SECRET_KEY_BASE=tmp

ADD Gemfile Gemfile.lock .ruby-version /app/
RUN bundle config set --local without 'development test'; bundle install

# Release builds pass the image tag as CODE_VERSION. Other builds show the git
# revision in the footer: pass --build-arg GIT_SHA=<sha>, or build from a git
# checkout (the .git directory is part of the build context) and it is read
# from there.
ARG CODE_VERSION
ENV CODE_VERSION=${CODE_VERSION}
ARG GIT_SHA

COPY . /app
RUN if [ -n "$GIT_SHA" ]; then \
      echo "$GIT_SHA" > REVISION; \
    elif git rev-parse HEAD > REVISION.tmp 2>/dev/null; then \
      mv REVISION.tmp REVISION; \
    fi; \
    rm -f REVISION.tmp; \
    echo "REVISION: $(cat REVISION 2>/dev/null || echo none)"
RUN bin/rails assets:precompile

COPY entrypoint.sh /usr/bin/
RUN chmod +x /usr/bin/entrypoint.sh
ENTRYPOINT ["entrypoint.sh"]
EXPOSE 80

CMD ["rails", "server", "-b", "0.0.0.0", "--port=80"]
