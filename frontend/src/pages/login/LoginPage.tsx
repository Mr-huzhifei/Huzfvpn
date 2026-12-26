import { useCallback, useEffect, useMemo, useState } from 'react';
import { useTranslation } from 'react-i18next';
import {
  Alert,
  Button,
  ConfigProvider,
  Form,
  Input,
  Layout,
  Popover,
  Select,
  Space,
  Spin,
  message,
} from 'antd';
import {
  DesktopOutlined,
  KeyOutlined,
  LockOutlined,
  MoonFilled,
  MoonOutlined,
  SettingOutlined,
  SunOutlined,
  UserOutlined,
} from '@ant-design/icons';

import { FormProvider, useForm } from 'react-hook-form';
import { HttpUtil, LanguageManager } from '@/utils';
import { FormField, rhfZodValidate } from '@/components/form/rhf';
import { setMessageInstance } from '@/utils/messageBus';
import { pauseAnimationsUntilLeave, themeModeKey, useTheme } from '@/hooks/useTheme';
import { LoginFormSchema, TwoFactorCodeSchema, type LoginFormValues } from '@/schemas/login';
import loginLogo from '@/assets/login-logo.png';
import './LoginPage.css';

type LoginForm = LoginFormValues;

const basePath = window.X_UI_BASE_PATH || '';

export default function LoginPage() {
  const { t } = useTranslation();
  const { mode, isDark, isUltra, cycleTheme: advanceTheme, antdThemeConfig } = useTheme();
  const [messageApi, messageContextHolder] = message.useMessage();

  useEffect(() => {
    setMessageInstance(messageApi);
  }, [messageApi]);

  const [fetched, setFetched] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [loginError, setLoginError] = useState('');
  const [twoFactorEnable, setTwoFactorEnable] = useState(false);
  const methods = useForm<LoginForm>({
    defaultValues: { username: '', password: '', twoFactorCode: '' },
  });
  const [lang, setLang] = useState<string>(() => LanguageManager.getLanguage());

  useEffect(() => {
    let cancelled = false;
    (async () => {
      const msg = await HttpUtil.post('/getTwoFactorEnable');
      if (cancelled) return;
      if (msg.success) setTwoFactorEnable(!!msg.obj);
      setFetched(true);
    })();
    return () => {
      cancelled = true;
    };
  }, []);

  const onSubmit = useCallback(async (values: LoginForm) => {
    setSubmitting(true);
    setLoginError('');
    try {
      const msg = await HttpUtil.post('/login', values);
      if (msg.success) {
        window.location.href = basePath + 'panel/';
      } else if (msg.msg) {
        setLoginError(msg.msg);
      }
    } finally {
      setSubmitting(false);
    }
  }, []);

  const onLangChange = useCallback((next: string) => {
    setLang(next);
    LanguageManager.setLanguage(next);
  }, []);

  const cycleTheme = useCallback(() => {
    pauseAnimationsUntilLeave('login-theme-cycle');
    advanceTheme();
  }, [advanceTheme]);

  const pageClass = useMemo(() => {
    const classes = ['login-app'];
    if (isDark) classes.push('is-dark');
    if (isUltra) classes.push('is-ultra');
    return classes.join(' ');
  }, [isDark, isUltra]);

  const languageOptions = useMemo(
    () =>
      (LanguageManager.supportedLanguages as { value: string; name: string; icon: string }[]).map(
        (language) => ({
          value: language.value,
          label: (
            <Space size={8}>
              <span aria-hidden="true">{language.icon}</span>
              <span>{language.name}</span>
            </Space>
          ),
        }),
      ),
    [],
  );

  const themeIcon =
    mode === 'system' ? (
      <DesktopOutlined aria-hidden />
    ) : !isDark ? (
      <SunOutlined aria-hidden />
    ) : !isUltra ? (
      <MoonOutlined aria-hidden />
    ) : (
      <MoonFilled aria-hidden />
    );
  const themeLabel = `${t('menu.theme')}: ${t(themeModeKey(mode, isUltra))}`;
  const brandName = t('pages.login.brandName');
  const brandConsole = t('pages.login.brandConsole');
  const separator = brandConsole === '控制台' ? '' : ' ';

  return (
    <ConfigProvider theme={antdThemeConfig}>
      {messageContextHolder}
      <Layout className={pageClass}>
        <Layout.Content className="login-content">
          <div className="fx-login-wrap">
            <div className="fx-grid-layer" aria-hidden="true" />
            <div className="fx-glow fx-glow-1" aria-hidden="true" />
            <div className="fx-glow fx-glow-2" aria-hidden="true" />

            {fetched && (
              <div className="fx-setting-section">
                <Popover
                  rootClassName={isDark ? 'dark' : 'light'}
                  title={t('menu.settings')}
                  placement="bottomRight"
                  trigger="click"
                  content={
                    <div className="fx-settings-content">
                      <Button
                        id="login-theme-cycle"
                        type="text"
                        icon={themeIcon}
                        title={themeLabel}
                        aria-label={themeLabel}
                        onClick={cycleTheme}
                        className="fx-theme-action"
                      >
                        <span>{t('menu.theme')}</span>
                        <span className="fx-theme-value">{t(themeModeKey(mode, isUltra))}</span>
                      </Button>
                      <label className="fx-language-label" htmlFor="login-language-select">
                        {t('pages.settings.language')}
                      </label>
                      <Select
                        id="login-language-select"
                        className="fx-language-select"
                        value={lang}
                        options={languageOptions}
                        onChange={onLangChange}
                        aria-label={t('pages.settings.language')}
                      />
                    </div>
                  }
                >
                  <Button
                    shape="circle"
                    size="large"
                    className="fx-setting-btn"
                    aria-label={t('menu.settings')}
                    title={t('menu.settings')}
                    icon={<SettingOutlined aria-hidden />}
                  />
                </Popover>
              </div>
            )}

            <div id="login" className="fx-login-card">
              <div className="fx-brand">
                <div className="fx-brand-mark">
                  <img
                    className="fx-app-logo"
                    src={loginLogo}
                    width={52}
                    height={52}
                    alt={`${brandName}${separator}${brandConsole}`}
                  />
                </div>
                <div className="fx-brand-titles">
                  <h1>
                    {brandName}
                    {separator}
                    <span className="fx-accent">{brandConsole}</span>
                  </h1>
                  <p>{t('pages.login.brandSubtitle')}</p>
                </div>
              </div>

              <div className="fx-divider" aria-hidden="true" />

              {!fetched ? (
                <div className="fx-spin-box">
                  <Spin size="large" />
                </div>
              ) : (
                <FormProvider {...methods}>
                  <Form
                    layout="vertical"
                    className="login-form"
                    onFinish={methods.handleSubmit(onSubmit)}
                  >
                    <FormField
                      name="username"
                      label={t('username')}
                      rules={{ validate: rhfZodValidate(LoginFormSchema.shape.username) }}
                    >
                      <Input
                        prefix={<UserOutlined aria-hidden />}
                        autoComplete="username"
                        size="large"
                        placeholder={t('username')}
                        autoFocus
                      />
                    </FormField>

                    <FormField
                      name="password"
                      label={t('password')}
                      rules={{ validate: rhfZodValidate(LoginFormSchema.shape.password) }}
                    >
                      <Input.Password
                        prefix={<LockOutlined aria-hidden />}
                        autoComplete="current-password"
                        size="large"
                        placeholder={t('password')}
                      />
                    </FormField>

                    {twoFactorEnable && (
                      <FormField
                        name="twoFactorCode"
                        label={t('twoFactorCode')}
                        rules={{ validate: rhfZodValidate(TwoFactorCodeSchema) }}
                      >
                        <Input
                          prefix={<KeyOutlined aria-hidden />}
                          autoComplete="one-time-code"
                          size="large"
                          placeholder={t('twoFactorCode')}
                        />
                      </FormField>
                    )}

                    {loginError && (
                      <Alert
                        type="error"
                        showIcon
                        message={loginError}
                        className="fx-login-alert"
                      />
                    )}

                    <Form.Item className="submit-row">
                      <Button
                        type="primary"
                        htmlType="submit"
                        loading={submitting}
                        size="large"
                        block
                        className="fx-login-btn"
                      >
                        {t('login')}
                      </Button>
                    </Form.Item>
                  </Form>
                </FormProvider>
              )}
            </div>
          </div>
        </Layout.Content>
      </Layout>
    </ConfigProvider>
  );
}
